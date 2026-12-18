import '../core/utils/date_helpers.dart';
import '../core/utils/formatters.dart';
import '../models/transaction_model.dart';

/// Rentang tanggal (keduanya termasuk).
class DateSpan {
  final DateTime start;
  final DateTime end;
  const DateSpan(this.start, this.end);

  bool contains(DateTime date) {
    final day = dateOnly(date);
    return !day.isBefore(start) && !day.isAfter(end);
  }
}

enum StatsPeriod {
  day('Harian'),
  week('Mingguan'),
  month('Bulanan'),
  year('Tahunan');

  final String label;
  const StatsPeriod(this.label);

  /// Jumlah batang pada grafik tren (periode terpilih ada di paling kanan).
  int get trendLength {
    switch (this) {
      case StatsPeriod.day:
        return 7;
      case StatsPeriod.week:
        return 6;
      case StatsPeriod.month:
        return 6;
      case StatsPeriod.year:
        return 5;
    }
  }

  /// Rentang periode yang memuat [anchor]. Minggu dimulai hari Senin.
  DateSpan spanOf(DateTime anchor) {
    final d = dateOnly(anchor);
    switch (this) {
      case StatsPeriod.day:
        return DateSpan(d, d);
      case StatsPeriod.week:
        final start = DateTime(d.year, d.month, d.day - (d.weekday - 1));
        return DateSpan(start, DateTime(start.year, start.month, start.day + 6));
      case StatsPeriod.month:
        return DateSpan(
            DateTime(d.year, d.month, 1), DateTime(d.year, d.month + 1, 0));
      case StatsPeriod.year:
        return DateSpan(DateTime(d.year, 1, 1), DateTime(d.year, 12, 31));
    }
  }

  /// Menggeser [anchor] sejauh [steps] periode (negatif = ke belakang).
  DateTime shift(DateTime anchor, int steps) {
    final d = dateOnly(anchor);
    switch (this) {
      case StatsPeriod.day:
        return DateTime(d.year, d.month, d.day + steps);
      case StatsPeriod.week:
        return DateTime(d.year, d.month, d.day + 7 * steps);
      case StatsPeriod.month:
        return addMonths(d, steps);
      case StatsPeriod.year:
        return addMonths(d, 12 * steps);
    }
  }

  /// Judul periode, mis. "Desember 2026".
  String titleOf(DateTime anchor) {
    final span = spanOf(anchor);
    switch (this) {
      case StatsPeriod.day:
        return Formatters.fullDateWithDay(span.start);
      case StatsPeriod.week:
        if (span.start.month == span.end.month) {
          return '${span.start.day} – ${span.end.day} '
              '${Formatters.monthShort(span.end)} ${span.end.year}';
        }
        return '${Formatters.dayMonth(span.start)} – '
            '${Formatters.dayMonth(span.end)} ${span.end.year}';
      case StatsPeriod.month:
        return Formatters.monthYear(span.start);
      case StatsPeriod.year:
        return '${span.start.year}';
    }
  }

  /// Label pendek di bawah batang grafik.
  String shortLabelOf(DateTime anchor) {
    final span = spanOf(anchor);
    switch (this) {
      case StatsPeriod.day:
        return Formatters.dayMonth(span.start);
      case StatsPeriod.week:
        return Formatters.dayMonth(span.start);
      case StatsPeriod.month:
        return Formatters.monthShort(span.start);
      case StatsPeriod.year:
        return '${span.start.year}';
    }
  }
}

class PeriodTotals {
  final double income;
  final double expense;
  const PeriodTotals(this.income, this.expense);

  double get net => income - expense;
}

class CategoryTotal {
  final String category;
  final double amount;

  /// Bagian dari total pengeluaran, 0.0 sampai 1.0.
  final double share;
  const CategoryTotal(this.category, this.amount, this.share);
}

class TrendBucket {
  final DateSpan span;
  final String label;
  final double income;
  final double expense;
  final bool selected;

  const TrendBucket({
    required this.span,
    required this.label,
    required this.income,
    required this.expense,
    required this.selected,
  });
}

/// Hitungan statistik dari daftar transaksi.
/// Transfer antar-dompet dan utang/piutang bukan transaksi, jadi tidak ikut.
class FinanceStats {
  final List<TransactionModel> transactions;
  const FinanceStats(this.transactions);

  PeriodTotals totals(DateSpan span) {
    var income = 0.0;
    var expense = 0.0;
    for (final t in transactions) {
      if (!span.contains(t.date)) continue;
      if (t.isIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return PeriodTotals(income, expense);
  }

  /// Pengeluaran per kategori, terbesar di urutan pertama.
  List<CategoryTotal> expenseByCategory(DateSpan span) {
    final sums = <String, double>{};
    var total = 0.0;
    for (final t in transactions) {
      if (t.isIncome || !span.contains(t.date)) continue;
      sums[t.category] = (sums[t.category] ?? 0) + t.amount;
      total += t.amount;
    }
    final result = [
      for (final e in sums.entries)
        CategoryTotal(e.key, e.value, total == 0 ? 0.0 : e.value / total),
    ];
    result.sort((a, b) {
      final byAmount = b.amount.compareTo(a.amount);
      return byAmount != 0 ? byAmount : a.category.compareTo(b.category);
    });
    return result;
  }

  /// Total per periode untuk grafik; periode yang memuat [anchor] paling kanan.
  List<TrendBucket> trend(StatsPeriod period, DateTime anchor) {
    final buckets = <TrendBucket>[];
    for (var i = period.trendLength - 1; i >= 0; i--) {
      final a = period.shift(anchor, -i);
      final span = period.spanOf(a);
      final t = totals(span);
      buckets.add(TrendBucket(
        span: span,
        label: period.shortLabelOf(a),
        income: t.income,
        expense: t.expense,
        selected: i == 0,
      ));
    }
    return buckets;
  }
}
