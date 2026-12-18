import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rafin/models/transaction_model.dart';
import 'package:rafin/services/finance_storage.dart';
import 'package:rafin/services/finance_store.dart';
import 'package:rafin/services/receipt_pdf.dart';

void main() {
  late MemoryStorage storage;
  late FinanceStore store;
  final now = DateTime(2026, 12, 11);

  setUp(() async {
    storage = MemoryStorage();
    store = FinanceStore(storage: storage, clock: () => now);
    await store.load();
    store.resetToEmpty();
  });

  test('catatan transaksi tersimpan, diubah, dan dikosongkan', () async {
    final wallet = store.wallets.first.id;
    store.addTransaction(
      title: 'Makan',
      category: 'Makanan',
      amount: 25000,
      type: TransactionType.expense,
      date: now,
      walletId: wallet,
      note: '  Patungan bertiga  ',
    );
    final t = store.transactions.single;
    expect(t.note, 'Patungan bertiga');
    expect(t.number, 'RFN-20261211-${t.id.toString().padLeft(6, '0')}');

    await store.saved;
    final reloaded = FinanceStore(storage: storage, clock: () => now);
    await reloaded.load();
    expect(reloaded.transactions.single.note, 'Patungan bertiga');

    store.updateTransaction(
      id: t.id!,
      title: 'Makan',
      category: 'Makanan',
      amount: 25000,
      type: TransactionType.expense,
      date: now,
      walletId: wallet,
      note: '   ',
    );
    expect(store.transactions.single.note, isNull);
    expect(store.transactions.single.hasNote, isFalse);
  });

  test('profil bawaan, validasi, dan tersimpan', () async {
    expect(store.profile.name, 'Rafly');
    expect(store.profile.initials, 'R');

    store.saveProfile(name: '  Budi   Santoso ', email: 'budi@mail.com');
    expect(store.profile.name, 'Budi Santoso');
    expect(store.profile.initials, 'BS');
    expect(store.profile.firstName, 'Budi');

    expect(() => store.saveProfile(name: ''), throwsA(isA<FinanceException>()));
    expect(() => store.saveProfile(name: 'A', email: 'bukan-email'),
        throwsA(isA<FinanceException>()));
    expect(() => store.saveProfile(name: 'A', phone: '12'),
        throwsA(isA<FinanceException>()));

    await store.saved;
    final reloaded = FinanceStore(storage: storage, clock: () => now);
    await reloaded.load();
    expect(reloaded.profile.name, 'Budi Santoso');
    expect(reloaded.profile.email, 'budi@mail.com');
  });

  test('data lama tanpa catatan dan profil tetap terbaca', () async {
    final map = jsonDecode(storage.data!) as Map<String, dynamic>;
    map.remove('profile');
    final old = FinanceStore(
        storage: MemoryStorage(jsonEncode(map)), clock: () => now);
    await old.load();
    expect(old.profile.name, 'Rafly');
  });

  test('struk PDF terbentuk, termasuk teks dengan emoji', () async {
    final t = TransactionModel(
      id: 123,
      title: 'Kopi ☕ pagi',
      category: 'Makanan',
      amount: 18000,
      type: TransactionType.expense,
      date: now,
      walletId: 1,
      note: 'Catatan “panjang” – dengan emoji \u{1F600}',
    );
    final bytes = await ReceiptPdf.build(ReceiptData(
      transaction: t,
      walletName: 'Tunai',
      ownerName: 'Rafly',
      printedAt: DateTime(2026, 12, 11, 10, 52),
    ));
    expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
    expect(ReceiptPdf.safeText('Kopi ☕ pagi'), 'Kopi pagi');
    expect(ReceiptPdf.printedLabel(DateTime(2026, 12, 11, 9, 5)),
        '11 Des 2026, 09.05');
  });
}
