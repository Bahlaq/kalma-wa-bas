import '../quiz/quiz_models.dart';

/// Names for a duel or for two teams of up to 10.
class RosterDraft {
  bool teams = false;
  String side0 = 'أحمد';
  String side1 = 'محمد';
  String team0 = 'الصقور';
  String team1 = 'النمور';
  final List<String> members0 = ['عمر', 'ليث'];
  final List<String> members1 = ['محمد', 'خالد'];

  static const maxMembers = 10;

  List<String> membersOf(int side) => side == 0 ? members0 : members1;

  void addMember(int side) {
    final list = membersOf(side);
    if (list.length >= maxMembers) return;
    list.add('');
  }

  void removeMember(int side, int index) {
    final list = membersOf(side);
    if (list.length <= 1 || index < 0 || index >= list.length) return;
    list.removeAt(index);
  }

  List<QuizSide> toSides() {
    if (!teams) {
      return [
        QuizSide(name: _clean(side0, 'أحمد')),
        QuizSide(name: _clean(side1, 'محمد')),
      ];
    }
    return [
      QuizSide(name: _clean(team0, 'الصقور'), members: _people(members0, const ['عمر'])),
      QuizSide(name: _clean(team1, 'النمور'), members: _people(members1, const ['محمد'])),
    ];
  }

  static String _clean(String value, String fallback) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? fallback : trimmed;
  }

  static List<String> _people(List<String> raw, List<String> fallback) {
    final cleaned = raw.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return cleaned.isEmpty ? fallback : cleaned;
  }
}
