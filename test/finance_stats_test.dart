import 'package:flutter_test/flutter_test.dart';
import 'package:rafin/models/transaction_model.dart';
import 'package:rafin/services/finance_stats.dart';

TransactionModel tx(
  DateTime date,
  double amount, {
  bool income = false,
  String category = 'Makanan',
}) =>
    TransactionModel(
      id: date.millisecondsSinceEpoch + amount.toInt(),
      title: 't',
      category: category,
      amount: amount,
      type: income ? TransactionType.income : TransactionType.expense,
      date: date,
      walletId: 1,
    );

void main() {
  // 10 Des 2026 adalah hari Kamis.
  final anchor = DateTime(2026, 12, 10);

  test('rentang periode: minggu mulai Senin, bulan, tahun', () {
    final week = StatsPeriod.week.spanOf(anchor);
    expect(week.start, DateTime(2026, 12, 7));
    expect(week.end, DateTime(2026, 12, 13));

    final sunday = StatsPeriod.week.spanOf(DateTime(2026, 12, 13));
    expect(sunday.start, DateTime(2026, 12, 7));

    final month = StatsPeriod.month.spanOf(anchor);
    expect(month.start, DateTime(2026, 12, 1));
    expect(month.end, DateTime(2026, 12, 31));

    final year = StatsPeriod.year.spanOf(anchor);
    expect(year.start, DateTime(2026, 1, 1));
    expect(year.end, DateTime(2026, 12, 31));

    final day = StatsPeriod.day.spanOf(DateTime(2026, 12, 10, 15, 30));
    expect(day.start, DateTime(2026, 12, 10));
    expect(day.end, DateTime(2026, 12, 10));
  });

  test('geser periode lintas bulan dan tahun', () {
    expect(StatsPeriod.month.shift(DateTime(2026, 3, 31), -1),
        DateTime(2026, 2, 28));
    expect(StatsPeriod.month.shift(DateTime(2026, 1, 15), -1),
        DateTime(2025, 12, 15));
    expect(StatsPeriod.day.shift(DateTime(2026, 1, 1), -1),
        DateTime(2025, 12, 31));
    expect(StatsPeriod.week.shift(anchor, -1), DateTime(2026, 12, 3));
    expect(StatsPeriod.year.shift(DateTime(2024, 2, 29), 1),
        DateTime(2025, 2, 28));
  });

  test('total pemasukan, pengeluaran, dan saldo bersih', () {
    final stats = FinanceStats([
      tx(DateTime(2026, 12, 1), 5000000, income: true, category: 'Gaji'),
      tx(DateTime(2026, 12, 5), 1200000, category: 'Tagihan'),
      tx(DateTime(2026, 12, 9), 300000, category: 'Makanan'),
      tx(DateTime(2026, 11, 30), 999999, category: 'Makanan'), // bulan lain
    ]);
    final totals = stats.totals(StatsPeriod.month.spanOf(anchor));
    expect(totals.income, 5000000);
    expect(totals.expense, 1500000);
    expect(totals.net, 3500000);
  });

  test('pengeluaran per kategori terurut dan bagiannya benar', () {
    final stats = FinanceStats([
      tx(DateTime(2026, 12, 5), 600000, category: 'Tagihan'),
      tx(DateTime(2026, 12, 6), 300000, category: 'Makanan'),
      tx(DateTime(2026, 12, 7), 100000, category: 'Makanan'),
      tx(DateTime(2026, 12, 8), 900000, income: true, category: 'Gaji'),
    ]);
    final result = stats.expenseByCategory(StatsPeriod.month.spanOf(anchor));
    expect(result.map((e) => e.category), ['Tagihan', 'Makanan']);
    expect(result.first.amount, 600000);
    expect(result.first.share, closeTo(0.6, 1e-9));
    expect(result.last.share, closeTo(0.4, 1e-9));
    expect(stats.expenseByCategory(StatsPeriod.day.spanOf(DateTime(2026, 1, 1))),
        isEmpty);
  });

  test('tren: jumlah batang, urutan, dan batang terpilih paling kanan', () {
    final stats = FinanceStats([
      tx(DateTime(2026, 12, 10), 100000),
      tx(DateTime(2026, 12, 9), 50000),
      tx(DateTime(2026, 12, 9), 200000, income: true, category: 'Gaji'),
    ]);

    final days = stats.trend(StatsPeriod.day, anchor);
    expect(days.length, 7);
    expect(days.last.selected, isTrue);
    expect(days.where((b) => b.selected).length, 1);
    expect(days.last.expense, 100000);
    expect(days[5].expense, 50000);
    expect(days[5].income, 200000);
    expect(days.first.span.start, DateTime(2026, 12, 4));

    expect(stats.trend(StatsPeriod.week, anchor).length, 6);
    expect(stats.trend(StatsPeriod.month, anchor).length, 6);
    final years = stats.trend(StatsPeriod.year, anchor);
    expect(years.length, 5);
    expect(years.first.span.start, DateTime(2022, 1, 1));
  });
}
