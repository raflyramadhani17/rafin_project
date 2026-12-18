import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../core/utils/date_helpers.dart';
import '../core/utils/formatters.dart';
import '../data/dummy_data.dart';
import '../models/budget_model.dart';
import '../models/calendar_event.dart';
import '../models/debt_model.dart';
import '../models/profile_model.dart';
import '../models/recurring_model.dart';
import '../models/transaction_model.dart';
import '../models/transfer_model.dart';
import '../models/wallet_model.dart';
import 'finance_storage.dart';

/// Kesalahan input yang pesannya aman ditampilkan ke pengguna.
class FinanceException implements Exception {
  final String message;
  const FinanceException(this.message);

  @override
  String toString() => message;
}

/// Pusat semua data dan aturan keuangan.
/// Setiap perubahan langsung disimpan dan memberi tahu tampilan.
class FinanceStore extends ChangeNotifier {
  final FinanceStorage storage;

  /// Sumber "hari ini", bisa diganti saat tes.
  final DateTime Function() clock;

  FinanceStore({FinanceStorage? storage, DateTime Function()? clock})
      : storage = storage ?? PrefsStorage(),
        clock = clock ?? DateTime.now;

  final List<WalletModel> _wallets = [];
  final List<TransactionModel> _transactions = [];
  final List<TransferModel> _transfers = [];
  final List<DebtModel> _debts = [];
  final List<RecurringModel> _recurring = [];
  final List<BudgetModel> _budgets = [];
  ProfileModel? _profile;

  int _nextId = 100;
  int _autoCreated = 0;
  Future<void>? _loading;
  Future<void> _saving = Future<void>.value();
  bool _loaded = false;
  bool _persist = true;

  bool get isLoaded => _loaded;
  DateTime get today => dateOnly(clock());

  /// Selesai ketika semua penyimpanan yang antre sudah ditulis.
  Future<void> get saved => _saving;

  /// Profil pemilik. Nama awal "Rafly" (sama seperti sapaan sebelumnya).
  ProfileModel get profile =>
      _profile ??= ProfileModel(name: 'Rafly', joinedAt: today);

  List<WalletModel> get wallets => List.unmodifiable(_wallets);
  List<TransferModel> get transfers => List.unmodifiable(_transfers);

  /// Terbaru di urutan pertama.
  List<TransactionModel> get transactions {
    final list = List<TransactionModel>.of(_transactions);
    list.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return list;
  }

  /// Yang belum lunas di atas, diurutkan dari jatuh tempo terdekat.
  List<DebtModel> get debts {
    final list = List<DebtModel>.of(_debts);
    list.sort((a, b) {
      final aPaid = a.status == DebtStatus.paid ? 1 : 0;
      final bPaid = b.status == DebtStatus.paid ? 1 : 0;
      return aPaid != bPaid ? aPaid - bPaid : a.dueDate.compareTo(b.dueDate);
    });
    return list;
  }

  /// Anggaran "semua pengeluaran" di atas, lalu per kategori (A-Z).
  List<BudgetModel> get budgets {
    final list = List<BudgetModel>.of(_budgets);
    list.sort((a, b) {
      if (a.isOverall != b.isOverall) return a.isOverall ? -1 : 1;
      return a.label.compareTo(b.label);
    });
    return list;
  }

  List<RecurringModel> get recurring {
    final list = List<RecurringModel>.of(_recurring);
    list.sort((a, b) => a.nextDate.compareTo(b.nextDate));
    return list;
  }

  // ---------------------------------------------------------------- Muat/simpan

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    String? raw;
    var canSave = true;
    try {
      raw = await storage.read();
    } catch (e) {
      // Gagal membaca: jangan timpa data lama dengan data contoh.
      debugPrint('RAFIN: gagal membaca data: $e');
      canSave = false;
    }

    if (raw == null) {
      _seed();
    } else {
      try {
        _decode(raw);
      } catch (e) {
        debugPrint('RAFIN: data rusak, disimpan sebagai cadangan: $e');
        try {
          await storage.backup(raw);
        } catch (_) {
          canSave = false;
        }
        _seed();
      }
    }

    _persist = canSave;
    _loaded = true;
    _autoCreated += _runSchedules();
    _commit();
  }

  void _clear() {
    _wallets.clear();
    _transactions.clear();
    _transfers.clear();
    _debts.clear();
    _recurring.clear();
    _budgets.clear();
  }

  void _seed() {
    _clear();
    _wallets.addAll(DummyData.wallets);
    _transactions.addAll(DummyData.transactions);
    _budgets.addAll(DummyData.budgets);
    _nextId = 100;
  }

  void _decode(String raw) {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    List<T> parse<T>(String key, T Function(Map<String, dynamic>) from) =>
        (map[key] as List<dynamic>)
            .map((e) => from(e as Map<String, dynamic>))
            .toList();

    final wallets = parse('wallets', WalletModel.fromMap);
    final transactions = parse('transactions', TransactionModel.fromMap);
    final transfers = parse('transfers', TransferModel.fromMap);
    final debts = parse('debts', DebtModel.fromMap);
    final recurring = parse('recurring', RecurringModel.fromMap);
    var nextId = map['nextId'] as int;

    // Data lama (sebelum fitur anggaran) tidak punya 'budgets'. Supaya kartu
    // anggaran di Beranda tetap tampil seperti sebelumnya, dibuatkan satu
    // anggaran bulanan; bisa diubah atau dihapus di halaman Anggaran.
    final List<BudgetModel> budgets;
    if (map['budgets'] == null) {
      budgets = [
        BudgetModel(id: nextId++, limit: DummyData.monthlyBudget),
      ];
    } else {
      budgets = parse('budgets', BudgetModel.fromMap);
    }

    _clear();
    _wallets.addAll(wallets);
    _transactions.addAll(transactions);
    _transfers.addAll(transfers);
    _debts.addAll(debts);
    _recurring.addAll(recurring);
    _budgets.addAll(budgets);
    _nextId = nextId;
    final profile = map['profile'];
    _profile = profile == null
        ? null
        : ProfileModel.fromMap(profile as Map<String, dynamic>);
  }

  String _encode() => jsonEncode({
        'nextId': _nextId,
        'wallets': _wallets.map((e) => e.toMap()).toList(),
        'transactions': _transactions.map((e) => e.toMap()).toList(),
        'transfers': _transfers.map((e) => e.toMap()).toList(),
        'debts': _debts.map((e) => e.toMap()).toList(),
        'recurring': _recurring.map((e) => e.toMap()).toList(),
        'budgets': _budgets.map((e) => e.toMap()).toList(),
        'profile': profile.toMap(),
      });

  void _commit() {
    if (_persist) {
      final data = _encode();
      _saving = _saving.then((_) => storage.write(data)).catchError((Object e) {
        debugPrint('RAFIN: gagal menyimpan: $e');
      });
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------- Profil

  void saveProfile({
    required String name,
    String email = '',
    String phone = '',
    int? avatarColor,
  }) {
    final cleanName = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanName.isEmpty) throw const FinanceException('Nama wajib diisi.');
    if (cleanName.length > 40) {
      throw const FinanceException('Nama maksimal 40 karakter.');
    }
    final cleanEmail = email.trim();
    if (cleanEmail.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(cleanEmail)) {
      throw const FinanceException('Format email tidak valid.');
    }
    final cleanPhone = phone.trim();
    if (cleanPhone.isNotEmpty &&
        !RegExp(r'^\+?[0-9 \-]{8,16}$').hasMatch(cleanPhone)) {
      throw const FinanceException('Nomor HP tidak valid.');
    }
    _profile = ProfileModel(
      name: cleanName,
      email: cleanEmail,
      phone: cleanPhone,
      avatarColor: avatarColor ?? profile.avatarColor,
      joinedAt: profile.joinedAt,
    );
    _commit();
  }

  /// Menghapus semua data (termasuk contoh) dan menyisakan satu dompet Tunai.
  void resetToEmpty() {
    _clear();
    _wallets.add(WalletModel(
        id: _newId(), name: 'Tunai', type: WalletType.cash, initialBalance: 0));
    _commit();
  }

  int _newId() => _nextId++;

  // ---------------------------------------------------------------- Validasi

  void _checkAmount(double amount) {
    if (amount <= 0) throw const FinanceException('Nominal harus lebih dari 0.');
  }

  void _checkWallet(int id) {
    if (walletById(id) == null) {
      throw const FinanceException('Pilih dompet terlebih dahulu.');
    }
  }

  void _checkFunds(int walletId, double amount) {
    final balance = balanceOf(walletId);
    if (amount > balance) {
      throw FinanceException(
          'Saldo ${walletName(walletId)} tidak cukup (${Formatters.rupiah(balance)}).');
    }
  }

  void _checkNotFuture(DateTime date) {
    if (dateOnly(date).isAfter(today)) {
      throw const FinanceException('Tanggal tidak boleh di masa depan.');
    }
  }

  // ---------------------------------------------------------------- Dompet

  WalletModel? walletById(int id) {
    for (final w in _wallets) {
      if (w.id == id) return w;
    }
    return null;
  }

  String walletName(int id) => walletById(id)?.name ?? 'Dompet';

  double balanceOf(int walletId) {
    var total = walletById(walletId)?.initialBalance ?? 0.0;
    for (final t in _transactions) {
      if (t.walletId == walletId) total += t.isIncome ? t.amount : -t.amount;
    }
    for (final t in _transfers) {
      if (t.fromWalletId == walletId) total -= t.amount;
      if (t.toWalletId == walletId) total += t.amount;
    }
    for (final d in _debts) {
      // Utang: pokok masuk, pembayaran keluar. Piutang: kebalikannya.
      final sign = d.isPayable ? 1 : -1;
      if (d.walletId == walletId) total += sign * d.amount;
      for (final p in d.payments) {
        if (p.walletId == walletId) total -= sign * p.amount;
      }
    }
    return total;
  }

  double get totalBalance =>
      _wallets.fold(0.0, (sum, w) => sum + balanceOf(w.id));

  void saveWallet({
    int? id,
    required String name,
    required WalletType type,
    required double initialBalance,
  }) {
    final clean = name.trim();
    if (clean.isEmpty) throw const FinanceException('Nama dompet wajib diisi.');
    if (_wallets.any(
        (w) => w.id != id && w.name.toLowerCase() == clean.toLowerCase())) {
      throw const FinanceException('Nama dompet sudah dipakai.');
    }
    final wallet = WalletModel(
      id: id ?? _newId(),
      name: clean,
      type: type,
      initialBalance: initialBalance,
    );
    final index = _wallets.indexWhere((w) => w.id == id);
    if (index >= 0) {
      _wallets[index] = wallet;
    } else {
      _wallets.add(wallet);
    }
    _commit();
  }

  bool isWalletUsed(int id) =>
      _transactions.any((t) => t.walletId == id) ||
      _transfers.any((t) => t.fromWalletId == id || t.toWalletId == id) ||
      _recurring.any((r) => r.walletId == id) ||
      _debts.any(
          (d) => d.walletId == id || d.payments.any((p) => p.walletId == id));

  void deleteWallet(int id) {
    if (_wallets.length <= 1) {
      throw const FinanceException('Minimal harus ada satu dompet.');
    }
    if (isWalletUsed(id)) {
      throw const FinanceException(
          'Dompet masih dipakai di transaksi, transfer, utang, atau jadwal.');
    }
    _wallets.removeWhere((w) => w.id == id);
    _commit();
  }

  // ---------------------------------------------------------------- Transaksi

  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => !t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get monthExpense => _transactions
      .where((t) =>
          !t.isIncome &&
          t.date.year == today.year &&
          t.date.month == today.month)
      .fold(0.0, (sum, t) => sum + t.amount);

  TransactionModel? transactionById(int id) {
    for (final t in _transactions) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Mengembalikan peringatan anggaran yang baru tercapai (80% / 100%)
  /// karena transaksi ini; kosong jika tidak ada.
  List<BudgetAlert> addTransaction({
    required String title,
    required String category,
    required double amount,
    required TransactionType type,
    required DateTime date,
    required int walletId,
    String? note,
  }) {
    _checkAmount(amount);
    _checkWallet(walletId);
    _checkNotFuture(date);
    final clean = title.trim();
    final months = {_monthStart(date)};
    final before = _levelSnapshot(months);
    _transactions.add(TransactionModel(
      id: _newId(),
      title: clean.isEmpty ? category : clean,
      category: category,
      amount: amount,
      type: type,
      date: dateOnly(date),
      walletId: walletId,
      note: _cleanNote(note),
    ));
    final alerts = _newAlerts(before, months);
    _commit();
    return alerts;
  }

  /// Mengubah transaksi. Saldo dompet dan anggaran ikut dihitung ulang.
  List<BudgetAlert> updateTransaction({
    required int id,
    required String title,
    required String category,
    required double amount,
    required TransactionType type,
    required DateTime date,
    required int walletId,
    String? note,
  }) {
    final index = _transactions.indexWhere((t) => t.id == id);
    if (index < 0) throw const FinanceException('Transaksi tidak ditemukan.');
    _checkAmount(amount);
    _checkWallet(walletId);
    _checkNotFuture(date);
    final old = _transactions[index];
    final clean = title.trim();
    final months = {_monthStart(old.date), _monthStart(date)};
    final before = _levelSnapshot(months);
    _transactions[index] = TransactionModel(
      id: old.id,
      title: clean.isEmpty ? category : clean,
      category: category,
      amount: amount,
      type: type,
      date: dateOnly(date),
      walletId: walletId,
      recurringId: old.recurringId,
      note: _cleanNote(note),
    );
    final alerts = _newAlerts(before, months);
    _commit();
    return alerts;
  }

  String? _cleanNote(String? note) {
    final clean = note?.trim() ?? '';
    return clean.isEmpty ? null : clean;
  }

  void deleteTransaction(int id) {
    _transactions.removeWhere((t) => t.id == id);
    _commit();
  }

  // ---------------------------------------------------------------- Anggaran

  DateTime _monthStart(DateTime d) => DateTime(d.year, d.month, 1);

  /// Total pengeluaran pada bulan [month]; isi [category] untuk satu kategori.
  double spentInMonth(DateTime month, {String? category}) {
    var total = 0.0;
    for (final t in _transactions) {
      if (t.isIncome) continue;
      if (t.date.year != month.year || t.date.month != month.month) continue;
      if (category != null && t.category != category) continue;
      total += t.amount;
    }
    return total;
  }

  BudgetStatus budgetStatus(BudgetModel budget, DateTime month) =>
      BudgetStatus(budget, spentInMonth(month, category: budget.category));

  List<BudgetStatus> budgetStatuses(DateTime month) =>
      [for (final b in budgets) budgetStatus(b, month)];

  BudgetSummary budgetSummary(DateTime month) {
    final statuses = budgetStatuses(month);
    if (statuses.isEmpty) {
      return const BudgetSummary(limit: 0, spent: 0, attention: 0);
    }
    final attention =
        statuses.where((s) => s.level != BudgetLevel.safe).length;
    final overall = statuses.where((s) => s.budget.isOverall).toList();
    if (overall.isNotEmpty) {
      return BudgetSummary(
        limit: overall.first.limit,
        spent: overall.first.spent,
        attention: attention,
      );
    }
    return BudgetSummary(
      limit: statuses.fold(0.0, (sum, s) => sum + s.limit),
      spent: statuses.fold(0.0, (sum, s) => sum + s.spent),
      attention: attention,
    );
  }

  /// [category] kosong = anggaran untuk semua pengeluaran.
  void saveBudget({int? id, String? category, required double limit}) {
    _checkAmount(limit);
    if (_budgets.any((b) => b.id != id && b.category == category)) {
      throw FinanceException(category == null
          ? 'Anggaran untuk semua pengeluaran sudah ada.'
          : 'Anggaran $category sudah ada.');
    }
    final budget =
        BudgetModel(id: id ?? _newId(), category: category, limit: limit);
    final index = _budgets.indexWhere((b) => b.id == id);
    if (index >= 0) {
      _budgets[index] = budget;
    } else {
      _budgets.add(budget);
    }
    _commit();
  }

  void deleteBudget(int id) {
    _budgets.removeWhere((b) => b.id == id);
    _commit();
  }

  String _levelKey(BudgetModel b, DateTime month) =>
      '${b.id}|${month.year}-${month.month}';

  Map<String, BudgetLevel> _levelSnapshot(Iterable<DateTime> months) => {
        for (final m in months)
          for (final b in _budgets) _levelKey(b, m): budgetStatus(b, m).level,
      };

  /// Anggaran yang levelnya naik dibanding [before] (mis. aman -> 80%).
  List<BudgetAlert> _newAlerts(
      Map<String, BudgetLevel> before, Iterable<DateTime> months) {
    final alerts = <BudgetAlert>[];
    for (final m in months) {
      final isCurrent = m.year == today.year && m.month == today.month;
      final when = isCurrent ? '' : ' (${Formatters.monthYear(m)})';
      for (final b in _budgets) {
        final status = budgetStatus(b, m);
        final old = before[_levelKey(b, m)] ?? BudgetLevel.safe;
        if (status.level.index > old.index) {
          alerts.add(BudgetAlert(
            budget: b,
            level: status.level,
            text:
                '${status.title}$when ${status.statement}: ${Formatters.rupiah(status.spent)} dari ${Formatters.rupiah(status.limit)}.',
          ));
        }
      }
    }
    alerts.sort((a, b) => b.level.index.compareTo(a.level.index));
    return alerts;
  }

  // ---------------------------------------------------------------- Transfer

  void addTransfer({
    required int fromWalletId,
    required int toWalletId,
    required double amount,
    required DateTime date,
    String note = '',
  }) {
    _checkWallet(fromWalletId);
    _checkWallet(toWalletId);
    if (fromWalletId == toWalletId) {
      throw const FinanceException('Dompet asal dan tujuan harus berbeda.');
    }
    _checkAmount(amount);
    _checkNotFuture(date);
    _checkFunds(fromWalletId, amount);
    _transfers.add(TransferModel(
      id: _newId(),
      fromWalletId: fromWalletId,
      toWalletId: toWalletId,
      amount: amount,
      date: dateOnly(date),
      note: note.trim(),
    ));
    _commit();
  }

  void deleteTransfer(int id) {
    _transfers.removeWhere((t) => t.id == id);
    _commit();
  }

  // ---------------------------------------------------------------- Utang/piutang

  DebtModel? debtById(int id) {
    for (final d in _debts) {
      if (d.id == id) return d;
    }
    return null;
  }

  double outstanding(DebtType type) => _debts
      .where((d) => d.type == type)
      .fold(0.0, (sum, d) => sum + d.remaining);

  void addDebt({
    required DebtType type,
    required String person,
    required double amount,
    required DateTime createdDate,
    required DateTime dueDate,
    String note = '',
    int? walletId,
  }) {
    final clean = person.trim();
    if (clean.isEmpty) throw const FinanceException('Nama wajib diisi.');
    _checkAmount(amount);
    _checkNotFuture(createdDate);
    if (dateOnly(dueDate).isBefore(dateOnly(createdDate))) {
      throw const FinanceException(
          'Jatuh tempo tidak boleh sebelum tanggal pencatatan.');
    }
    if (walletId != null) {
      _checkWallet(walletId);
      if (type == DebtType.receivable) _checkFunds(walletId, amount);
    }
    _debts.add(DebtModel(
      id: _newId(),
      type: type,
      person: clean,
      amount: amount,
      createdDate: dateOnly(createdDate),
      dueDate: dateOnly(dueDate),
      note: note.trim(),
      walletId: walletId,
    ));
    _commit();
  }

  void updateDebt({
    required int id,
    required String person,
    required double amount,
    required DateTime dueDate,
    String note = '',
  }) {
    final index = _debts.indexWhere((d) => d.id == id);
    if (index < 0) throw const FinanceException('Data tidak ditemukan.');
    final old = _debts[index];
    final clean = person.trim();
    if (clean.isEmpty) throw const FinanceException('Nama wajib diisi.');
    _checkAmount(amount);
    if (amount < old.paidAmount) {
      throw FinanceException(
          'Nominal tidak boleh kurang dari yang sudah dibayar (${Formatters.rupiah(old.paidAmount)}).');
    }
    if (dateOnly(dueDate).isBefore(old.createdDate)) {
      throw const FinanceException(
          'Jatuh tempo tidak boleh sebelum tanggal pencatatan.');
    }
    if (old.walletId != null && !old.isPayable && amount > old.amount) {
      _checkFunds(old.walletId!, amount - old.amount);
    }
    _debts[index] = old.copyWith(
      person: clean,
      amount: amount,
      dueDate: dateOnly(dueDate),
      note: note.trim(),
    );
    _commit();
  }

  void addDebtPayment({
    required int debtId,
    required double amount,
    required DateTime date,
    int? walletId,
  }) {
    final index = _debts.indexWhere((d) => d.id == debtId);
    if (index < 0) throw const FinanceException('Data tidak ditemukan.');
    final debt = _debts[index];
    _checkAmount(amount);
    _checkNotFuture(date);
    if (dateOnly(date).isBefore(debt.createdDate)) {
      throw const FinanceException(
          'Tanggal bayar tidak boleh sebelum tanggal pencatatan.');
    }
    if (amount > debt.remaining) {
      throw FinanceException(
          'Pembayaran melebihi sisa (${Formatters.rupiah(debt.remaining)}).');
    }
    if (walletId != null) {
      _checkWallet(walletId);
      if (debt.isPayable) _checkFunds(walletId, amount);
    }
    _debts[index] = debt.copyWith(payments: [
      ...debt.payments,
      DebtPayment(
          id: _newId(),
          amount: amount,
          date: dateOnly(date),
          walletId: walletId),
    ]);
    _commit();
  }

  void deleteDebtPayment(int debtId, int paymentId) {
    final index = _debts.indexWhere((d) => d.id == debtId);
    if (index < 0) return;
    final debt = _debts[index];
    _debts[index] = debt.copyWith(
        payments: debt.payments.where((p) => p.id != paymentId).toList());
    _commit();
  }

  void deleteDebt(int id) {
    _debts.removeWhere((d) => d.id == id);
    _commit();
  }

  // ---------------------------------------------------------------- Berulang

  RecurringModel? recurringById(int id) {
    for (final r in _recurring) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// [nextDate] adalah tanggal transaksi berikutnya. Jika sudah lewat atau
  /// hari ini, transaksinya langsung dibuat.
  void saveRecurring({
    int? id,
    required String title,
    required String category,
    required double amount,
    required TransactionType type,
    required int walletId,
    required Frequency frequency,
    required DateTime nextDate,
    int? totalCount,
  }) {
    final clean = title.trim();
    if (clean.isEmpty) throw const FinanceException('Nama jadwal wajib diisi.');
    _checkAmount(amount);
    _checkWallet(walletId);
    final old = id == null ? null : recurringById(id);
    final done = old?.doneCount ?? 0;
    if (totalCount != null && (totalCount < 1 || totalCount < done)) {
      throw FinanceException(done > 0
          ? 'Jumlah kejadian minimal $done (sudah tercatat).'
          : 'Jumlah kejadian minimal 1.');
    }
    final next = dateOnly(nextDate);
    // Anchor lama dipertahankan bila tanggal dan frekuensi tidak diubah.
    final kept = old != null && old.frequency == frequency && old.nextDate == next
        ? old
        : null;

    final model = RecurringModel(
      id: old?.id ?? _newId(),
      title: clean,
      category: category,
      amount: amount,
      type: type,
      walletId: walletId,
      frequency: frequency,
      anchorDate: kept?.anchorDate ?? next,
      nextIndex: kept?.nextIndex ?? 0,
      doneCount: done,
      totalCount: totalCount,
      active: old?.active ?? true,
    );
    final index = _recurring.indexWhere((r) => r.id == model.id);
    if (index >= 0) {
      _recurring[index] = model;
    } else {
      _recurring.add(model);
    }
    _runSchedules();
    _commit();
  }

  /// Saat diaktifkan lagi, jadwal yang terlewat selama jeda tidak dibuat.
  void setRecurringActive(int id, bool active) {
    final index = _recurring.indexWhere((r) => r.id == id);
    if (index < 0) return;
    var item = _recurring[index];
    if (active && !item.active) {
      var next = item.nextIndex;
      while (item.occurrence(next).isBefore(today)) {
        next++;
      }
      item = item.copyWith(nextIndex: next);
    }
    _recurring[index] = item.copyWith(active: active);
    _runSchedules();
    _commit();
  }

  /// Transaksi yang sudah terlanjur dibuat tetap tersimpan.
  void deleteRecurring(int id) {
    _recurring.removeWhere((r) => r.id == id);
    _commit();
  }

  /// Membuat transaksi untuk semua jadwal yang sudah jatuh tempo.
  /// Dipanggil saat aplikasi dibuka atau kembali aktif.
  void processRecurring() {
    if (!_loaded) return;
    final created = _runSchedules();
    if (created > 0) {
      _autoCreated += created;
      _commit();
    }
  }

  int _runSchedules() {
    var created = 0;
    for (var i = 0; i < _recurring.length; i++) {
      var r = _recurring[i];
      while (r.active && !r.isFinished && !r.nextDate.isAfter(today)) {
        _transactions.add(TransactionModel(
          id: _newId(),
          title: r.title,
          category: r.category,
          amount: r.amount,
          type: r.type,
          date: r.nextDate,
          walletId: r.walletId,
          recurringId: r.id,
        ));
        r = r.copyWith(nextIndex: r.nextIndex + 1, doneCount: r.doneCount + 1);
        created++;
      }
      _recurring[i] = r;
    }
    return created;
  }

  /// Jumlah transaksi otomatis yang belum diberitahukan ke pengguna.
  int takeAutoCreatedCount() {
    final n = _autoCreated;
    _autoCreated = 0;
    return n;
  }

  // ---------------------------------------------------------------- Kalender

  /// Agenda pada bulan [month], dikelompokkan per tanggal.
  Map<DateTime, List<CalendarEvent>> eventsForMonth(DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final result = <DateTime, List<CalendarEvent>>{};

    void add(CalendarEvent e) {
      final day = dateOnly(e.date);
      if (day.isBefore(start) || day.isAfter(end)) return;
      result.putIfAbsent(day, () => []).add(e);
    }

    for (final t in _transactions) {
      add(CalendarEvent(
        date: t.date,
        title: t.title,
        category: t.category,
        amount: t.amount,
        isIncome: t.isIncome,
        status: CalendarEventStatus.recorded,
      ));
    }

    for (final r in _recurring.where((r) => r.active)) {
      var index = r.nextIndex;
      var done = r.doneCount;
      while (!r.occurrence(index).isAfter(end) &&
          (r.totalCount == null || done < r.totalCount!)) {
        add(CalendarEvent(
          date: r.occurrence(index),
          title: r.title,
          category: r.category,
          amount: r.amount,
          isIncome: r.isIncome,
          status: CalendarEventStatus.scheduled,
        ));
        index++;
        done++;
      }
    }

    for (final d in _debts.where((d) => d.status != DebtStatus.paid)) {
      add(CalendarEvent(
        date: d.dueDate,
        title: '${d.type.label}: ${d.person}',
        category: d.type.label,
        amount: d.remaining,
        isIncome: !d.isPayable,
        status: CalendarEventStatus.due,
      ));
    }

    return result;
  }
}
