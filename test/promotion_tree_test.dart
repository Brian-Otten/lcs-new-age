import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/basemode/review_mode.dart';
import 'package:lcs_new_age/creature/creature.dart';

class _Member extends Fake implements Creature {
  _Member(this.id, this._boss);

  @override
  final int id;
  int? _boss;
  int reads = 0;

  @override
  int? get hireId {
    reads++;
    return _boss;
  }

  @override
  set hireId(int? value) => _boss = value;
}

void main() {
  test('keeps leader and sibling order with recruits before their boss', () {
    final roster = <Creature>[
      _Member(5, 3),
      _Member(7, null),
      _Member(3, 1),
      _Member(2, 1),
      _Member(1, null),
      _Member(4, 3),
      _Member(8, 7),
    ];
    final levels = [99];
    sortbyhire(roster, levels);
    expect(roster.map((c) => c.id), [7, 8, 1, 3, 5, 4, 2]);
    expect(levels, [0, 1, 0, 1, 2, 2, 1]);

    roster[4].hireId = 1;
    sortbyhire(roster, levels);
    expect(roster.map((c) => c.id), [7, 8, 1, 3, 4, 5, 2]);
    expect(levels, [0, 1, 0, 1, 2, 1, 1]);
  });

  test('missing contacts and cycles stay outside the displayed tree', () {
    final roster = <Creature>[
      _Member(1, null),
      _Member(2, 99),
      _Member(3, 2),
      _Member(4, 5),
      _Member(5, 4),
      _Member(6, 6),
      _Member(7, 1),
    ];
    final levels = <int>[];
    sortbyhire(roster, levels);
    expect(roster.map((c) => c.id), [1, 7]);
    expect(levels, [0, 1]);
  });

  test('a large branching roster needs only one pass over contacts', () {
    final members = [
      for (var i = 0; i < 128; i++) _Member(i, i == 0 ? null : (i - 1) ~/ 3),
    ];
    final roster = <Creature>[...members];
    final levels = <int>[];
    sortbyhire(roster, levels);

    final expected = <(int, int)>[];
    void visit(int id, int depth) {
      expected.add((id, depth));
      for (var i = id * 3 + 1; i <= id * 3 + 3 && i < members.length; i++) {
        visit(i, depth + 1);
      }
    }

    visit(0, 0);
    expect([for (var i = 0; i < roster.length; i++) (roster[i].id, levels[i])],
        expected);
    expect(members.fold<int>(0, (n, c) => n + c.reads), members.length);
  });
}
