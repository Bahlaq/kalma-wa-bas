/// League ids stored on players as tags `lg:<id>`.
const List<String> leagueIds = [
  'all',
  'jor',
  'spl',
  'egy',
  'botola',
  'tun',
  'alg',
  'uae',
  'qsl',
  'irq',
  'kwt',
  'leb',
  'syr',
  'omn',
  'epl',
  'laliga',
  'seriea',
  'bund',
  'ligue1',
  'ered',
  'ligapt',
  'superlig',
  'bel',
  'sco',
  'bra',
  'arg',
  'ligamx',
  'mls',
  'jleague',
  'kleague',
  'csl',
  'psl',
  'npfl',
  'aleague',
];

const Map<String, String> leagueL10n = {
  'all': 'leagueAll',
  'jor': 'leagueJor',
  'spl': 'leagueSpl',
  'egy': 'leagueEgy',
  'botola': 'leagueBotola',
  'tun': 'leagueTun',
  'alg': 'leagueAlg',
  'uae': 'leagueUae',
  'qsl': 'leagueQsl',
  'irq': 'leagueIrq',
  'kwt': 'leagueKwt',
  'leb': 'leagueLeb',
  'syr': 'leagueSyr',
  'omn': 'leagueOmn',
  'epl': 'leagueEpl',
  'laliga': 'leagueLaliga',
  'seriea': 'leagueSeriea',
  'bund': 'leagueBund',
  'ligue1': 'leagueLigue1',
  'ered': 'leagueEred',
  'ligapt': 'leagueLigapt',
  'superlig': 'leagueSuperlig',
  'bel': 'leagueBel',
  'sco': 'leagueSco',
  'bra': 'leagueBra',
  'arg': 'leagueArg',
  'ligamx': 'leagueLigamx',
  'mls': 'leagueMls',
  'jleague': 'leagueJleague',
  'kleague': 'leagueKleague',
  'csl': 'leagueCsl',
  'psl': 'leaguePsl',
  'npfl': 'leagueNpfl',
  'aleague': 'leagueAleague',
};

const List<String> arabLeagueIds = [
  'jor',
  'spl',
  'egy',
  'botola',
  'tun',
  'alg',
  'uae',
  'qsl',
  'irq',
  'kwt',
  'leb',
  'syr',
  'omn',
];

const List<String> europeLeagueIds = [
  'epl',
  'laliga',
  'seriea',
  'bund',
  'ligue1',
  'ered',
  'ligapt',
  'superlig',
  'bel',
  'sco',
];

const List<String> worldLeagueIds = [
  ...europeLeagueIds,
  'bra',
  'arg',
  'ligamx',
  'mls',
  'jleague',
  'kleague',
  'csl',
  'psl',
  'npfl',
  'aleague',
];

/// Leagues offered under a pack/scope. Europe never lists Botola, etc.
List<String> leaguesForPack(String pack) {
  final body = switch (pack) {
    'arab' => arabLeagueIds,
    'europe' || 'legends' => europeLeagueIds,
    'world' => worldLeagueIds,
    _ => leagueIds.where((id) => id != 'all').toList(),
  };
  return ['all', ...body];
}

bool leagueFitsPack(String league, String pack) {
  if (league == 'all') return true;
  return leaguesForPack(pack).contains(league);
}
