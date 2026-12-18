import 'package:flutter_test/flutter_test.dart';
import 'package:rafin/models/transaction_filter.dart';
import 'package:rafin/models/transaction_model.dart';

TransactionModel tx({
  String title = 'Makan Siang',
  String category = 'Makanan',
  double amount = 45000,
  TransactionType type = TransactionType.expense,
  DateTime? date,
  int walletId = 1,
}) =>
    TransactionModel(
      id: 1,
      title: title,
      category: category,
      amount: amount,
      type: type,
      date: date ?? DateTime(2026, 12, 10),
      walletId: walletId,
    );

void main() {
  final today = DateTime(2026, 12, 10);

  test('filter kosong meloloskan semuanya', () {
    final f = TransactionFilter();
    expect(f.isActive, isFalse);
    expect(f.matchesTransaction(tx(), 'Tunai'), isTrue);
  });

  test('pencarian: judul, kategori, dompet, nominal; tidak peka huruf besar', () {
    final t = tx(title: 'Makan Siang', amount: 45000);
    bool search(String q) =>
        (TransactionFilter()..query = q).matchesTransaction(t, 'E-Wallet');

    expect(search('siang'), isTrue);
    expect(search('MAKANAN'), isTrue);
    expect(search('e-wallet'), isTrue);
    expect(search('45000'), isTrue);
    expect(search('45.000'), isTrue);
    expect(search('pengeluaran'), isTrue);
    expect(search('makan bensin'), isFalse); // semua kata harus cocok
    expect(search('makan 45000'), isTrue);
    expect(search('pemasukan'), isFalse);
  });

  test('filter kategori dan dompet', () {
    final t = tx(category: 'Makanan', walletId: 2);
    expect((TransactionFilter()..category = 'Makanan').matchesTransaction(t, 'x'),
        isTrue);
    expect((TransactionFilter()..category = 'Belanja').matchesTransaction(t, 'x'),
        isFalse);
    expect((TransactionFilter()..walletId = 2).matchesTransaction(t, 'x'),
        isTrue);
    expect((TransactionFilter()..walletId = 1).matchesTransaction(t, 'x'),
        isFalse);
  });

  test('pilihan tanggal cepat', () {
    final f = TransactionFilter();

    f.setPreset(DatePreset.today, today);
    expect(f.matchesDate(DateTime(2026, 12, 10)), isTrue);
    expect(f.matchesDate(DateTime(2026, 12, 9)), isFalse);

    f.setPreset(DatePreset.week, today);
    expect(f.from, DateTime(2026, 12, 4));
    expect(f.matchesDate(DateTime(2026, 12, 4)), isTrue);
    expect(f.matchesDate(DateTime(2026, 12, 3)), isFalse);

    f.setPreset(DatePreset.thisMonth, today);
    expect(f.matchesDate(DateTime(2026, 12, 1)), isTrue);
    expect(f.matchesDate(DateTime(2026, 11, 30)), isFalse);

    f.setPreset(DatePreset.lastMonth, today);
    expect(f.matchesDate(DateTime(2026, 11, 30)), isTrue);
    expect(f.matchesDate(DateTime(2026, 12, 1)), isFalse);

    f.setPreset(DatePreset.all, today);
    expect(f.matchesDate(DateTime(2000, 1, 1)), isTrue);
    expect(f.activeCount, 0);
  });

  test('bulan lalu di bulan Januari menunjuk ke Desember tahun sebelumnya', () {
    final f = TransactionFilter()..setPreset(DatePreset.lastMonth, DateTime(2026, 1, 15));
    expect(f.from, DateTime(2025, 12, 1));
    expect(f.to, DateTime(2025, 12, 31));
  });

  test('rentang kustom dan jumlah filter aktif', () {
    final f = TransactionFilter()
      ..setCustom(DateTime(2026, 12, 3, 14), DateTime(2026, 12, 5))
      ..category = 'Makanan'
      ..walletId = 1;
    expect(f.matchesDate(DateTime(2026, 12, 3)), isTrue);
    expect(f.matchesDate(DateTime(2026, 12, 5)), isTrue);
    expect(f.matchesDate(DateTime(2026, 12, 6)), isFalse);
    expect(f.activeCount, 3);
    expect(f.isActive, isTrue);

    final copy = f.clone()..category = null;
    expect(f.category, 'Makanan'); // salinan tidak mengubah aslinya
    expect(copy.activeCount, 2);
  });
}
