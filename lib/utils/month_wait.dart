import 'dart:async';

/// A transient HQ order. Only explicitly marked reports consult this scope.
/// The real input reader remains in charge of all decisions and encounters.
class MonthWait {
  MonthWait(this.start, this.startFunds, this.startIncome, this.startExpense)
    : goal = DateTime.utc(start.year, start.month + 1);

  static MonthWait? get current => Zone.current[MonthWait] as MonthWait?;
  Future<void> runDay(Future<void> Function() advance) {
    _showingProgress = true;
    return runZoned(advance, zoneValues: {MonthWait: this});
  }

  // An Escape queued while the progress screen was visible belongs to
  // that screen, never to the first real question of the day.
  bool _showingProgress = false;
  void beforePrompt(int Function() poll, int empty, int escape) {
    if (!_showingProgress) return;
    _showingProgress = false;
    while (true) {
      final key = poll();
      if (key == empty) return;
      if (key == escape) stop('Stopped at headquarters.');
    }
  }

  final DateTime start, goal;
  final int startFunds, startIncome, startExpense;
  int days = 0;
  int get duration =>
      goal.difference(DateTime.utc(start.year, start.month, start.day)).inDays;
  bool stopAfterTurn = false;
  String? reason;
  bool get canRepeat => reason == null || reason == 'Stopped at headquarters.';
  void stop(String why) => reason ??= why;

  // Keep the original orders, even if an activity finishes during a turn.
  final _orders = <Object, String>{};
  final _xp = <Object, int>{};
  final _notices = <String, int>{};
  final _polls = <Object, List<String>>{};

  // Surveys are snapshots, so retain the last complete one per pollster.
  void recordPoll(Object pollster, List<String> results) {
    _polls[pollster] = results;
  }

  List<String> rows = [];
  int active = 0;

  void trained(Object member, int gained) {
    if (gained > 0) _xp[member] = (_xp[member] ?? 0) + gained;
  }

  void note(String message) {
    final text = message.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isNotEmpty) _notices[text] = (_notices[text] ?? 0) + 1;
  }

  // Wrap instead of losing the outcome of a longer message at the right edge.
  Iterable<String> _wrap(String text) sync* {
    while (text.length > 77) {
      final space = text.lastIndexOf(' ', 77);
      final cut = space > 0 ? space : 77;
      yield text.substring(0, cut);
      text = text.substring(cut).trimLeft();
    }
    if (text.isNotEmpty) yield text;
  }

  void update(Iterable<WaitMember> members) {
    if (stopAfterTurn) stop('Stopped at headquarters.');
    final current = {for (final m in members) m.person: m};
    if (_orders.keys.any((person) => !current.containsKey(person))) {
      stop('A member left the roster.');
    }
    final changed = <String>[];
    final ongoing = <String>[];
    for (final m in current.values) {
      final original = _orders[m.person];
      if (original != null && !m.alive) stop('${m.name} died.');
      if (original != null && m.inCustody && !_detained.contains(m.person)) {
        stop('${m.name} was taken into custody.');
      }
      if (!m.alive) continue;
      if (m.inCustody) _detained.add(m.person);
      _orders.putIfAbsent(m.person, () => m.order);
      final gain = _xp[m.person] ?? 0;
      final xp = gain > 0 ? '   +$gain XP' : '';
      final name = _clip(m.name, 21).padRight(22);
      if (original != null && original.isNotEmpty && original != m.order) {
        changed.add(
          '$name$original -> ${m.order.isEmpty ? "Ended" : m.order}$xp',
        );
      } else if (m.order.isNotEmpty || gain > 0) {
        ongoing.add('$name${m.order}$xp');
      }
    }
    _detained.removeWhere((person) => current[person]?.inCustody != true);
    active = current.values.where((m) => m.alive && m.order.isNotEmpty).length;
    rows = [
      ...changed,
      ...ongoing,
      if (_notices.isNotEmpty) '--- Events ---',
      for (final entry in _notices.entries)
        ..._wrap(
          entry.value == 1 ? entry.key : '${entry.key} (x${entry.value})',
        ),
      for (final poll in _polls.values)
        for (final line in poll) ..._wrap(line),
    ];
  }

  final _detained = <Object>{};
  static String _clip(String s, int n) =>
      s.length <= n ? s : '${s.substring(0, n - 3)}...';
  int get pages => (rows.length + 10) ~/ 11;
  String get progress {
    final filled = (days * 60 ~/ duration).clamp(0, 60);
    return '[${'=' * filled}${'-' * (60 - filled)}]';
  }

  void draw({
    required void Function(int, int, String) write,
    required String date,
    required String target,
    required int funds,
    required int income,
    required int expense,
    int? page,
  }) {
    final report = page != null;
    final delta = funds - startFunds;
    final total = '${delta < 0 ? "-" : "+"}\$${delta.abs()}';
    final title = !report
        ? 'FAST-FORWARD'
        : reason == null
        ? 'MONTH COMPLETE'
        : 'FAST-FORWARD STOPPED';
    write(0, 1, title);
    write(0, 32, date);
    write(0, 60, 'Money: \$$funds');
    write(2, 1, '$progress  $days / $duration days');
    write(3, 1, _clip(reason ?? 'To $target', 77));
    write(5, 1, 'Income: +\$${income - startIncome}');
    write(5, 27, 'Expenses: -\$${expense - startExpense}');
    write(5, 55, 'Net: $total');
    write(7, 1, '=== ACTIVITY REPORT ===');
    write(7, 49, 'Active assignments: $active');
    int y = 9;
    for (final row in rows.skip((page ?? 0) * 11).take(11)) {
      write(y++, 1, _clip(row, 77));
    }
    if (rows.isEmpty) write(9, 1, 'No current assignments.');
    if (report && pages > 1) write(21, 1, 'Page ${page + 1} of $pages');
    if (!report && rows.length > 11) {
      write(21, 1, 'And ${rows.length - 11} more...');
    }
  }
}

typedef WaitMember = ({
  Object person,
  String name,
  String order,
  bool alive,
  bool inCustody,
});
