import 'package:flutter_test/flutter_test.dart';
import 'package:lcs_new_age/engine/console.dart';
import 'package:lcs_new_age/engine/engine.dart';
import 'package:lcs_new_age/gamestate/game_state.dart';
import 'package:lcs_new_age/gamestate/ledger.dart';
import 'package:lcs_new_age/monthly/lcs_monthly.dart';

class _Report extends Console {
  final text = StringBuffer();

  @override
  void addstr(String s, {String? mouseClickKey}) {
    text.writeln(s);
    super.addstr(s, mouseClickKey: mouseClickKey);
  }

  @override
  Future<String> getkey() async => 'Enter';
}

void main() {
  Ledger loadOlderLedger() {
    final old = Ledger()
      ..addFunds(500, Income.donations)
      ..subtractFunds(100, Expense.rent);
    // Older versions predate ransom income and hospital expenses.
    final json = old.toJson();
    for (final key in ['income', 'dailyIncome']) {
      (json[key] as Map<String, dynamic>).remove('ransom');
    }
    for (final key in ['expense', 'dailyExpense']) {
      (json[key] as Map<String, dynamic>).remove('hospitalBills');
    }
    return Ledger.fromJson(json);
  }

  test(
    'old saves do not report nonexistent transactions as null amounts',
    () async {
      final oldState = gameState;
      final oldConsole = console;
      addTearDown(() {
        gameState = oldState;
        console = oldConsole;
      });
      final report = _Report();
      console = report;
      gameState = GameState()..ledger = loadOlderLedger();
      await fundReport(false);

      final text = report.text.toString();
      expect(text, contains('Donations'));
      expect(text, contains('Rent'));
      expect(text, isNot(contains('null')));
      expect(text, isNot(contains('Hospital Bills')));
      expect(text, isNot(contains('Ransoming Hostages')));
    },
  );

  test('missing categories start at zero without changing past totals', () {
    final restored = loadOlderLedger();
    expect(restored.income[Income.ransom], 0);
    expect(restored.dailyIncome[Income.ransom], 0);
    expect(restored.expense[Expense.hospitalBills], 0);
    expect(restored.dailyExpense[Expense.hospitalBills], 0);
    expect(restored.funds, 400);
    expect(restored.income[Income.donations], 500);
    expect(restored.dailyExpense[Expense.rent], 100);
    restored.addFunds(20, Income.ransom);
    restored.subtractFunds(10, Expense.hospitalBills);
    expect(restored.totalIncome, 520);
    expect(restored.totalExpense, 110);
    expect(restored.funds, 410);
    expect(Ledger.fromJson(restored.toJson()).toJson(), restored.toJson());
  });
}
