import 'package:flutter_test/flutter_test.dart';
import 'package:kosher_dart/kosher_dart.dart';
import 'package:maaser_tracker/models/cash_flow.dart';
import 'package:maaser_tracker/models/transaction_type.dart';

void main() {
  test('CashFlow serializes the fields persisted in Firestore', () {
    final date = DateTime(2026, 7, 13);
    final cashFlow = CashFlow(
      id: 'transaction-1',
      title: 'Consulting',
      amount: 1250.50,
      date: date,
      hebrewDate: JewishDate.fromDateTime(date),
      transactionType: TransactionType.income,
    );

    expect(cashFlow.toMap(), {
      'id': 'transaction-1',
      'title': 'Consulting',
      'amount': 1250.50,
      'date': date.millisecondsSinceEpoch,
      'transactionType': TransactionType.income.index,
    });
  });
}
