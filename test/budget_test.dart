import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rafin/models/budget_model.dart';
import 'package:rafin/models/transaction_model.dart';
import 'package:rafin/services/finance_storage.dart';
import 'package:rafin/services/finance_store.dart';

void main() {
  late DateTime now;
  late MemoryStorage storage;
  late FinanceStore store;
  late int cash;

  void spend(double amount, {String category = 'Makanan', DateTime? date}) {
    store.addTransaction(
      title: '',
      category: category,
      amount: amount,
      type: TransactionType.expense,
      date: date ?? now,
      walletId: cash,
    );
  }

  setUp(() async {
    now = DateTime(2026, 12, 10);
    storage = MemoryStorage();
    store = FinanceStore(storage: storage, clock: () => now);
    await store.load();
    store.resetToEmpty();
    cash = store.wallets.first.id;
  });

  test('pemakaian dihitung dari pengeluaran bulan dan kategori yang sama', () {
    store.saveBudget(category: 'Makanan', limit: 1000000);
    spend(200000);
    spend(50000, category: 'Belanja');
    spend(100000, date: DateTime(2026, 11, 20)); // bulan lain
    store.addTransaction(
      title: 'Gaji',
      category: 'Gaji',
      amount: 900000,
      type: TransactionType.income,
      date: now,
      walletId: cash,
    );

    final status = store.budgetStatus(store.budgets.single, now);
    expect(status.spent, 200000);
    expect(status.percent, 20);
    expect(status.level, BudgetLevel.safe);
    expect(store.spentInMonth(now), 250000);
  });

  test('peringatan muncul di 80% dan 100%, tidak berulang', () {
    store.saveBudget(category: 'Makanan', limit: 1000000);

    spend(700000);
    expect(store.budgetStatuses(now).single.level, BudgetLevel.safe);

    store.addTransaction(
      title: '',
      category: 'Makanan',
      amount: 100000,
      type: TransactionType.expense,
      date: now,
      walletId: cash,
    );
    expect(store.budgetStatuses(now).single.level, BudgetLevel.warning);

    // Pengeluaran berikutnya yang tetap di zona 80% tidak memberi peringatan baru.
    final quiet = store.addTransaction(
      title: '',
      category: 'Makanan',
      amount: 50000,
      type: TransactionType.expense,
      date: now,
      walletId: cash,
    );
    expect(quiet, isEmpty);

    final over = store.addTransaction(
      title: '',
      category: 'Makanan',
      amount: 150000,
      type: TransactionType.expense,
      date: now,
      walletId: cash,
    );
    expect(over.single.level, BudgetLevel.exceeded);
    expect(store.budgetStatuses(now).single.spent, 1000000);
  });

  test('tepat 80% sudah peringatan', () {
    store.saveBudget(category: 'Makanan', limit: 1000000);
    final alerts = store.addTransaction(
      title: '',
      category: 'Makanan',
      amount: 800000,
      type: TransactionType.expense,
      date: now,
      walletId: cash,
    );
    expect(alerts.single.level, BudgetLevel.warning);
  });

  test('anggaran otomatis berubah saat transaksi diedit atau dihapus', () {
    store.saveBudget(category: 'Makanan', limit: 1000000);
    spend(900000);
    final id = store.transactions.single.id!;
    expect(store.budgetStatuses(now).single.level, BudgetLevel.warning);

    store.updateTransaction(
      id: id,
      title: 'Makan',
      category: 'Makanan',
      amount: 100000,
      type: TransactionType.expense,
      date: now,
      walletId: cash,
    );
    expect(store.budgetStatuses(now).single.spent, 100000);

    // Pindah kategori: anggaran Makanan kosong lagi.
    store.updateTransaction(
      id: id,
      title: 'Makan',
      category: 'Belanja',
      amount: 100000,
      type: TransactionType.expense,
      date: now,
      walletId: cash,
    );
    expect(store.budgetStatuses(now).single.spent, 0);

    store.deleteTransaction(id);
    expect(store.spentInMonth(now), 0);
  });

  test('edit transaksi mengubah saldo dompet dan mempertahankan data lain', () {
    spend(300000);
    final old = store.transactions.single;
    expect(store.balanceOf(cash), -300000);

    store.updateTransaction(
      id: old.id!,
      title: '  ',
      category: 'Hiburan',
      amount: 120000,
      type: TransactionType.expense,
      date: DateTime(2026, 12, 8),
      walletId: cash,
    );
    final edited = store.transactionById(old.id!)!;
    expect(edited.title, 'Hiburan'); // judul kosong memakai nama kategori
    expect(edited.date, DateTime(2026, 12, 8));
    expect(store.balanceOf(cash), -120000);
    expect(store.transactions.length, 1);
  });

  test('edit ditolak bila tidak valid', () {
    spend(1000);
    final id = store.transactions.single.id!;
    expect(
        () => store.updateTransaction(
              id: id,
              title: '',
              category: 'Makanan',
              amount: 0,
              type: TransactionType.expense,
              date: now,
              walletId: cash,
            ),
        throwsA(isA<FinanceException>()));
    expect(
        () => store.updateTransaction(
              id: id,
              title: '',
              category: 'Makanan',
              amount: 5,
              type: TransactionType.expense,
              date: DateTime(2026, 12, 11),
              walletId: cash,
            ),
        throwsA(isA<FinanceException>()));
    expect(
        () => store.updateTransaction(
              id: 99999,
              title: '',
              category: 'Makanan',
              amount: 5,
              type: TransactionType.expense,
              date: now,
              walletId: cash,
            ),
        throwsA(isA<FinanceException>()));
  });

  test('satu anggaran per kategori', () {
    store.saveBudget(category: 'Makanan', limit: 100);
    store.saveBudget(limit: 500); // semua pengeluaran
    expect(() => store.saveBudget(category: 'Makanan', limit: 200),
        throwsA(isA<FinanceException>()));
    expect(() => store.saveBudget(limit: 900),
        throwsA(isA<FinanceException>()));
    expect(() => store.saveBudget(category: 'Belanja', limit: 0),
        throwsA(isA<FinanceException>()));

    // Mengubah anggaran yang sama tidak dianggap duplikat.
    final id = store.budgets.firstWhere((b) => b.category == 'Makanan').id;
    store.saveBudget(id: id, category: 'Makanan', limit: 250);
    expect(store.budgets.length, 2);
    expect(store.budgets.first.isOverall, isTrue);
  });

  test('ringkasan memakai anggaran total, atau jumlah kategori bila tidak ada', () {
    expect(store.budgetSummary(now).hasBudget, isFalse);

    store.saveBudget(category: 'Makanan', limit: 100000);
    store.saveBudget(category: 'Belanja', limit: 300000);
    spend(90000);
    var summary = store.budgetSummary(now);
    expect(summary.limit, 400000);
    expect(summary.spent, 90000);
    expect(summary.attention, 1);

    store.saveBudget(limit: 1000000);
    spend(10000, category: 'Hiburan');
    summary = store.budgetSummary(now);
    expect(summary.limit, 1000000);
    expect(summary.spent, 100000);
  });

  test('anggaran tersimpan dan terbaca kembali', () async {
    store.saveBudget(category: 'Makanan', limit: 750000);
    await store.saved;
    final reopened = FinanceStore(storage: storage, clock: () => now);
    await reopened.load();
    expect(reopened.budgets.single.category, 'Makanan');
    expect(reopened.budgets.single.limit, 750000);
  });

  test('data lama tanpa anggaran dimigrasi menjadi satu anggaran bulanan', () async {
    final legacy = jsonEncode({
      'nextId': 100,
      'wallets': [
        {'id': 1, 'name': 'Tunai', 'type': 'cash', 'initialBalance': 0},
      ],
      'transactions': [],
      'transfers': [],
      'debts': [],
      'recurring': [],
    });
    final s = FinanceStore(storage: MemoryStorage(legacy), clock: () => now);
    await s.load();
    expect(s.budgets.single.isOverall, isTrue);
    expect(s.budgets.single.limit, 3000000);
  });

  test('mulai dari kosong menghapus anggaran', () {
    store.saveBudget(category: 'Makanan', limit: 1);
    store.resetToEmpty();
    expect(store.budgets, isEmpty);
  });
}
