import '../core/utils/date_helpers.dart';
import '../core/utils/rupiah_input_formatter.dart';
import 'transaction_model.dart';

enum DatePreset {
  all('Semua waktu'),
  today('Hari ini'),
  week('7 hari terakhir'),
  thisMonth('Bulan ini'),
  lastMonth('Bulan lalu'),
  custom('Pilih tanggal');

  final String label;
  const DatePreset(this.label);
}

/// Pencarian + filter tanggal, kategori, dan dompet untuk Riwayat.
/// (Filter jenis transaksi ada di chip pada halaman Riwayat.)
class TransactionFilter {
  String query;
  DatePreset preset;
  DateTime? from;
  DateTime? to;
  String? category;
  int? walletId;

  TransactionFilter({
    this.query = '',
    this.preset = DatePreset.all,
    this.from,
    this.to,
    this.category,
    this.walletId,
  });

  TransactionFilter clone() => TransactionFilter(
        query: query,
        preset: preset,
        from: from,
        to: to,
        category: category,
        walletId: walletId,
      );

  /// Jumlah filter di luar kolom pencarian yang sedang aktif.
  int get activeCount =>
      (preset != DatePreset.all ? 1 : 0) +
      (category != null ? 1 : 0) +
      (walletId != null ? 1 : 0);

  bool get isActive => query.trim().isNotEmpty || activeCount > 0;

  /// Mengisi rentang tanggal sesuai pilihan cepat.
  void setPreset(DatePreset p, DateTime today) {
    final t = dateOnly(today);
    preset = p;
    switch (p) {
      case DatePreset.all:
      case DatePreset.custom:
        from = null;
        to = null;
      case DatePreset.today:
        from = t;
        to = t;
      case DatePreset.week:
        from = DateTime(t.year, t.month, t.day - 6);
        to = t;
      case DatePreset.thisMonth:
        from = DateTime(t.year, t.month, 1);
        to = DateTime(t.year, t.month + 1, 0);
      case DatePreset.lastMonth:
        from = DateTime(t.year, t.month - 1, 1);
        to = DateTime(t.year, t.month, 0);
    }
  }

  void setCustom(DateTime start, DateTime end) {
    preset = DatePreset.custom;
    from = dateOnly(start);
    to = dateOnly(end);
  }

  bool matchesDate(DateTime date) {
    final day = dateOnly(date);
    if (from != null && day.isBefore(from!)) return false;
    if (to != null && day.isAfter(to!)) return false;
    return true;
  }

  /// Nominal dalam beberapa bentuk agar bisa dicari: "45000" dan "45.000".
  static List<String> amountTexts(double amount) =>
      [amount.round().toString(), RupiahInputFormatter.format(amount)];

  /// Semua kata pada pencarian harus ditemukan di salah satu teks.
  bool matchesText(Iterable<String> texts) {
    final terms = query
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (terms.isEmpty) return true;
    final haystack = texts.join(' ').toLowerCase();
    return terms.every(haystack.contains);
  }

  bool matchesTransaction(TransactionModel t, String walletName) {
    if (!matchesDate(t.date)) return false;
    if (category != null && t.category != category) return false;
    if (walletId != null && t.walletId != walletId) return false;
    return matchesText([
      t.title,
      t.category,
      walletName,
      t.isIncome ? 'pemasukan' : 'pengeluaran',
      ...amountTexts(t.amount),
    ]);
  }
}
