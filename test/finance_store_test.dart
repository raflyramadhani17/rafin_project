import 'package:flutter_test/flutter_test.dart';
import 'package:rafin/models/debt_model.dart';
import 'package:rafin/models/recurring_model.dart';
import 'package:rafin/models/transaction_model.dart';
import 'package:rafin/models/wallet_model.dart';
import 'package:rafin/services/finance_storage.dart';
import 'package:rafin/services/finance_store.dart';

void main() {
  late DateTime now;
  late MemoryStorage storage;
  late FinanceStore store;
  late int cash;
  late int bank;

  setUp(() async {
    now = DateTime(2026, 1, 31);
    storage = MemoryStorage();
    store = FinanceStore(storage: storage, clock: () => now);
    await store.load();
    store.resetToEmpty();
    cash = store.wallets.first.id;
    store.saveWallet(
        name: 'Bank', type: WalletType.bank, initialBalance: 1000000);
    bank = store.wallets.last.id;
  });

  test('transfer memindahkan saldo tanpa mengubah pemasukan/pengeluaran', () {
    store.addTransfer(
        fromWalletId: bank, toWalletId: cash, amount: 400000, date: now);
    expect(store.balanceOf(bank), 600000);
    expect(store.balanceOf(cash), 400000);
    expect(store.totalBalance, 1000000);
    expect(store.totalIncome, 0);
    expect(store.totalExpense, 0);
  });

  test('transfer ditolak bila saldo kurang atau dompet sama', () {
    expect(
        () => store.addTransfer(
            fromWalletId: cash, toWalletId: bank, amount: 1, date: now),
        throwsA(isA<FinanceException>()));
    expect(
        () => store.addTransfer(
            fromWalletId: bank, toWalletId: bank, amount: 1, date: now),
        throwsA(isA<FinanceException>()));
  });

  test('utang dibayar bertahap sampai lunas', () {
    store.addDebt(
        type: DebtType.payable,
        person: 'Andi',
        amount: 500000,
        createdDate: now,
        dueDate: DateTime(2026, 2, 10),
        walletId: cash);
    final id = store.debts.single.id;
    expect(store.balanceOf(cash), 500000);

    store.addDebtPayment(debtId: id, amount: 200000, date: now, walletId: cash);
    expect(store.debtById(id)!.status, DebtStatus.partial);
    expect(
        () => store.addDebtPayment(debtId: id, amount: 400000, date: now),
        throwsA(isA<FinanceException>()));

    store.addDebtPayment(debtId: id, amount: 300000, date: now, walletId: cash);
    expect(store.debtById(id)!.status, DebtStatus.paid);
    expect(store.balanceOf(cash), 0);
    expect(store.totalIncome, 0);
    expect(store.totalExpense, 0);
  });

  test('piutang mengurangi dompet lalu kembali saat diterima', () {
    store.addDebt(
        type: DebtType.receivable,
        person: 'Budi',
        amount: 300000,
        createdDate: now,
        dueDate: now,
        walletId: bank);
    expect(store.balanceOf(bank), 700000);
    store.addDebtPayment(
        debtId: store.debts.single.id,
        amount: 300000,
        date: now,
        walletId: bank);
    expect(store.balanceOf(bank), 1000000);
  });

  test('jadwal bulanan tanggal 31 tidak bergeser dan tidak dobel', () {
    store.saveRecurring(
        title: 'Cicilan',
        category: 'Cicilan',
        amount: 100000,
        type: TransactionType.expense,
        walletId: bank,
        frequency: Frequency.monthly,
        nextDate: now,
        totalCount: 3);
    expect(store.transactions.length, 1);
    expect(store.recurring.single.nextDate, DateTime(2026, 2, 28));

    now = DateTime(2026, 6, 1);
    store.processRecurring();
    store.processRecurring();
    expect(store.transactions.map((t) => t.date), [
      DateTime(2026, 3, 31),
      DateTime(2026, 2, 28),
      DateTime(2026, 1, 31),
    ]);
    expect(store.recurring.single.isFinished, isTrue);
    expect(store.balanceOf(bank), 700000);
  });

  test('jadwal yang dijeda tidak menyusulkan transaksi', () {
    store.saveRecurring(
        title: 'Gaji',
        category: 'Gaji',
        amount: 100,
        type: TransactionType.income,
        walletId: cash,
        frequency: Frequency.daily,
        nextDate: DateTime(2026, 2, 1));
    final id = store.recurring.single.id;
    store.setRecurringActive(id, false);
    now = DateTime(2026, 2, 10);
    store.setRecurringActive(id, true);
    expect(store.transactions.single.date, DateTime(2026, 2, 10));
  });

  test('kalender memuat jadwal dan jatuh tempo', () {
    store.saveRecurring(
        title: 'Internet',
        category: 'Tagihan',
        amount: 300000,
        type: TransactionType.expense,
        walletId: bank,
        frequency: Frequency.weekly,
        nextDate: DateTime(2026, 2, 2));
    store.addDebt(
        type: DebtType.payable,
        person: 'Andi',
        amount: 50000,
        createdDate: now,
        dueDate: DateTime(2026, 2, 5));
    final events = store.eventsForMonth(DateTime(2026, 2));
    expect(events.keys.length, 5);
    expect(events[DateTime(2026, 2, 5)]!.single.amount, 50000);
  });

  test('dompet yang dipakai tidak bisa dihapus', () {
    store.addTransaction(
        title: '',
        category: 'Makanan',
        amount: 1000,
        type: TransactionType.expense,
        date: now,
        walletId: cash);
    expect(() => store.deleteWallet(cash), throwsA(isA<FinanceException>()));
  });

  test('data tersimpan dan terbaca kembali', () async {
    store.addTransfer(
        fromWalletId: bank, toWalletId: cash, amount: 250000, date: now);
    await store.saved;
    final reopened = FinanceStore(storage: storage, clock: () => now);
    await reopened.load();
    expect(reopened.balanceOf(cash), 250000);
    expect(reopened.wallets.length, 2);
  });

  test('data rusak dicadangkan, tidak hilang', () async {
    final broken = MemoryStorage('bukan json');
    final s = FinanceStore(storage: broken, clock: () => now);
    await s.load();
    expect(broken.backupData, 'bukan json');
    expect(s.wallets, isNotEmpty);
  });
}
