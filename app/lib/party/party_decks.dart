import 'dart:math';

import '../data/player_profiles.dart';
import '../data/players.dart';
import '../data/profile_overrides.dart';
import '../data/quiz_questions.dart';
import '../engine/models.dart';
import '../quiz/quiz_engine.dart';
import '../whoami/whoami_models.dart';
import 'party_models.dart';

class CuratedPlayer {
  const CuratedPlayer(this.player, this.profile);

  final Player player;
  final PlayerProfile profile;
}

Map<String, Player>? _byId;

Player? playerById(String id) {
  final index = _byId ??= {for (final player in builtinPlayers) player.id: player};
  return index[id];
}

const _placeholderClubs = {
  'بوندسليغا',
  'الدوري الألماني',
  'الدوري الإنجليزي',
  'الدوري الإسباني',
  'الدوري الإيطالي',
  'الدوري الفرنسي',
  'الدوري المغربي',
  'الدوري السعودي',
  'الدوري المصري',
  'الدوري التونسي',
  'الدوري الجزائري',
  'الدوري الأردني',
  'دوري الإمارات',
  'دوري قطر',
  'أندية عربية',
  'أندية أوروبية',
  'أندية عالمية',
};

bool _usableClubs(List<String> clubs) {
  if (clubs.isEmpty) return false;
  // Need at least one real club name, not only a league label.
  return clubs.any((c) => !_placeholderClubs.contains(c.trim()));
}

List<String> _cleanClubs(List<String> clubs) =>
    clubs.where((c) => !_placeholderClubs.contains(c.trim())).toList();

final Map<String, List<CuratedPlayer>> _peopleCache = {};

List<CuratedPlayer> curatedPeople(
  String scope,
  String difficulty, {
  String league = 'all',
}) {
  final key = '$scope|$difficulty|$league';
  final cached = _peopleCache[key];
  if (cached != null) return cached;
  final strict = _collect(scope, difficulty, league: league);
  final people =
      (difficulty == 'all' || strict.length >= 8)
          ? strict
          : _collect(scope, 'all', league: league);
  _peopleCache[key] = people;
  return people;
}

List<CuratedPlayer> _collect(
  String scope,
  String difficulty, {
  String league = 'all',
}) {
  final people = <CuratedPlayer>[];
  final ids = {...playerProfiles.keys, ...profileOverrides.keys};
  for (final id in ids) {
    final player = playerById(id);
    final raw = profileOverrides[id] ?? playerProfiles[id];
    if (player == null || raw == null || !_usableClubs(raw.clubs)) continue;
    if (difficulty != 'all' && player.difficulty != difficulty) continue;
    if (scope != 'all' && !player.tags.contains(scope)) continue;
    if (league != 'all' && !player.tags.contains('lg:$league')) continue;
    final cleaned = PlayerProfile(
      countryCode: raw.countryCode,
      countryName: raw.countryName,
      clubs: _cleanClubs(raw.clubs),
    );
    if (cleaned.clubs.isEmpty) continue;
    people.add(CuratedPlayer(player, cleaned));
  }
  return people;
}

List<PartyCard> trueFalseCards(String scope, String difficulty, Random random) {
  final pool = quizPool(builtinQuizQuestions, scope: scope, difficulty: difficulty);
  final cards = <PartyCard>[];
  for (final question in pool) {
    final truth = random.nextBool();
    final proposed = truth
        ? question.choices[question.answer]
        : question.choices[_wrongIndex(question.answer, random)];
    cards.add(
      PartyCard(
        id: 'tf-${question.id}-$proposed',
        prompt: question.prompt,
        lines: [proposed],
        choices: const ['صح', 'خطأ'],
        answer: truth ? 0 : 1,
      ),
    );
  }
  return cards;
}

int _wrongIndex(int answer, Random random) {
  final wrongs = [for (var i = 0; i < 4; i++) if (i != answer) i];
  return wrongs[random.nextInt(wrongs.length)];
}

List<PartyCard> speedCards(String scope, String difficulty) {
  final pool = quizPool(builtinQuizQuestions, scope: scope, difficulty: difficulty);
  return [
    for (final question in pool)
      PartyCard(
        id: 'speed-${question.id}',
        prompt: question.prompt,
        lines: const [],
        choices: question.choices,
        answer: question.answer,
      ),
  ];
}

List<PartyCard> linkCards(
  String scope,
  String difficulty,
  Random random, {
  String league = 'all',
}) {
  final people = curatedPeople(scope, difficulty, league: league);
  final countries = _countryCards(people, random);
  final clubs = _clubCards(people, random, hardOnly: difficulty == 'hard');
  final cards = switch (difficulty) {
    'easy' => countries,
    'hard' => clubs,
    _ => [...clubs, ...countries],
  };
  if (cards.length >= 4) return cards;
  return [...countries, ...clubs];
}

List<PartyCard> _countryCards(List<CuratedPlayer> people, Random random) {
  final grouped = <String, List<CuratedPlayer>>{};
  for (final person in people) {
    grouped.putIfAbsent(person.profile.countryName, () => []).add(person);
  }
  final cards = <PartyCard>[];
  for (final entry in grouped.entries) {
    final group = [...entry.value]..shuffle(random);
    var made = 0;
    for (var i = 0; i + 4 <= group.length && made < 3; i += 4) {
      final four = group.sublist(i, i + 4);
      if (!_uniqueNames(four)) continue;
      final distractors = _otherLabels(grouped.keys, entry.key, random);
      if (distractors.length < 3) continue;
      cards.add(_choiceCard(
        id: 'link-country-${four.map((p) => p.player.id).join('-')}',
        prompt: 'ما الذي يجمع هؤلاء؟',
        lines: [for (final person in four) person.player.name],
        answer: entry.key,
        distractors: distractors,
        random: random,
      ));
      made++;
    }
  }
  return cards;
}

List<PartyCard> _clubCards(List<CuratedPlayer> people, Random random, {required bool hardOnly}) {
  final grouped = <String, List<CuratedPlayer>>{};
  for (final person in people) {
    for (final club in person.profile.clubs.toSet()) {
      grouped.putIfAbsent(club, () => []).add(person);
    }
  }
  final cards = <PartyCard>[];
  for (final entry in grouped.entries) {
    final source = hardOnly
        ? entry.value.where((person) => person.profile.clubs.length >= 3).toList()
        : entry.value;
    final group = [...source]..shuffle(random);
    var made = 0;
    for (var i = 0; i + 4 <= group.length && made < 2; i += 4) {
      final four = group.sublist(i, i + 4);
      final common = _commonClubs(four);
      if (!_uniqueNames(four) || common.length != 1 || !common.contains(entry.key)) continue;
      final distractors = _otherLabels(grouped.keys, entry.key, random);
      if (distractors.length < 3) continue;
      cards.add(_choiceCard(
        id: 'link-club-${entry.key}-${four.map((p) => p.player.id).join('-')}',
        prompt: 'ما الذي يجمع هؤلاء؟',
        lines: [for (final person in four) person.player.name],
        answer: entry.key,
        distractors: distractors,
        random: random,
      ));
      made++;
    }
  }
  return cards;
}

List<PartyCard> careerCards(
  String scope,
  String difficulty,
  Random random, {
  String league = 'all',
}) {
  final people = curatedPeople(scope, difficulty, league: league);
  final cards = <PartyCard>[];
  for (final person in people) {
    final clubs = person.profile.clubs;
    final level =
        difficulty == 'all' ? _mixedLevel(person.player.id) : difficulty;
    final shown = _shownCareer(clubs, person.profile.countryName, level);
    if (shown.isEmpty) continue;
    final distractors = people
        .where((other) =>
            other.player.id != person.player.id &&
            other.player.name != person.player.name)
        .where((other) =>
            shown.every((line) => !other.profile.clubs.contains(line)))
        .map((other) => other.player.name)
        .toSet()
        .toList()
      ..shuffle(random);
    if (distractors.length < 3) continue;
    cards.add(_choiceCard(
      id: 'career-${person.player.id}-${shown.join('|')}',
      prompt: 'مين صاحب هالمسيرة؟',
      lines: shown,
      answer: person.player.name,
      distractors: distractors.take(3).toList(),
      random: random,
    ));
  }
  return cards;
}

List<WhoamiCard> whoamiCards(
  String scope,
  String difficulty, {
  String league = 'all',
}) {
  return [
    for (final person in curatedPeople(scope, difficulty, league: league))
      WhoamiCard(
        id: 'who-${person.player.id}',
        name: person.player.name,
        country: person.profile.countryName,
        clubs: person.profile.clubs,
      ),
  ];
}

String _mixedLevel(String id) {
  const levels = ['easy', 'medium', 'hard'];
  return levels[(id.hashCode & 0x7fffffff) % levels.length];
}

List<String> _shownClubs(List<String> clubs, String level) {
  if (clubs.isEmpty) return const [];
  if (level == 'hard') return [clubs.first];
  if (level == 'medium') {
    return clubs.length >= 2 ? clubs.sublist(0, 2) : clubs;
  }
  if (clubs.length <= 3) return clubs;
  return clubs.sublist(clubs.length - 3);
}

/// Career hints: if the player only has one club, add nationality as a second line.
List<String> _shownCareer(List<String> clubs, String country, String level) {
  final base = _shownClubs(clubs, level);
  if (base.isEmpty) return const [];
  if (base.length == 1 && country.trim().isNotEmpty) {
    return [...base, 'منتخب $country'];
  }
  return base;
}

bool _uniqueNames(List<CuratedPlayer> people) =>
    people.map((person) => person.player.name).toSet().length == people.length;

Set<String> _commonClubs(List<CuratedPlayer> people) {
  var common = people.first.profile.clubs.toSet();
  for (final person in people.skip(1)) {
    common = common.intersection(person.profile.clubs.toSet());
  }
  return common;
}

List<String> _otherLabels(Iterable<String> all, String answer, Random random) {
  final labels = all.where((label) => label != answer).toSet().toList()..shuffle(random);
  return labels.take(3).toList();
}

PartyCard _choiceCard({
  required String id,
  required String prompt,
  required List<String> lines,
  required String answer,
  required List<String> distractors,
  required Random random,
}) {
  final choices = [answer, ...distractors.take(3)]..shuffle(random);
  return PartyCard(
    id: id,
    prompt: prompt,
    lines: lines,
    choices: choices,
    answer: choices.indexOf(answer),
  );
}
