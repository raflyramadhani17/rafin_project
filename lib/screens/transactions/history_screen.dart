import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/formatters.dart';
import '../../models/debt_model.dart';
import '../../models/transaction_filter.dart';
import '../../models/transaction_model.dart';
import '../../services/finance_scope.dart';
import '../../services/finance_store.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';

enum _TypeFilter {
  all('Semua'),
  income('Pemasukan'),
  expense('Pengeluaran'),
  transfer('Transfer');

  final String label;
  const _TypeFilter(this.label);
}

class _Entry {
  final DateTime date;
  final Widget child;
  final double income;
  final double expense;
  const _Entry(this.date, this.child, {this.income = 0, this.expense = 0});
}

/// Riwayat semua mutasi, dengan pencarian dan filter.
/// Isi [walletId] untuk menampilkan satu dompet saja.
class HistoryScreen extends StatefulWidget {
  final int? walletId;
  const HistoryScreen({super.key, this.walletId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _TypeFilter _type = _TypeFilter.all;
  TransactionFilter _filter = TransactionFilter();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _hasFilter => _filter.isActive || _type != _TypeFilter.all;

  void _resetAll() {
    setState(() {
      _filter = TransactionFilter();
      _type = _TypeFilter.all;
      _search.clear();
    });
  }

  Future<void> _delete(String what, VoidCallback action) async {
    final yes = await confirmAction(
      context,
      title: 'Hapus $what?',
      message: 'Saldo dompet akan disesuaikan kembali.',
    );
    if (yes) action();
  }

  Future<void> _deleteTransaction(
      FinanceStore store, TransactionModel t) async {
    final yes = await confirmAction(
      context,
      title: 'Hapus transaksi?',
      message:
          '"${t.title}" sebesar ${Formatters.rupiah(t.amount)} akan dihapus dan saldo ${store.walletName(t.walletId)} disesuaikan kembali.',
    );
    if (yes) store.deleteTransaction(t.id!);
  }

  Future<void> _openFilters(FinanceStore store) async {
    final result = await showModalBottomSheet<TransactionFilter>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(
        initial: _filter.clone(),
        showWallets: widget.walletId == null,
        today: store.today,
      ),
    );
    if (result != null && mounted) setState(() => _filter = result);
  }

  List<_Entry> _entries(FinanceStore store) {
    final f = _filter;
    // Dompet yang dikunci halaman ini, atau dipilih lewat filter.
    final wallet = widget.walletId ?? f.walletId;
    final entries = <_Entry>[];

    for (final t in store.transactions) {
      if (_type == _TypeFilter.transfer) break;
      if (wallet != null && t.walletId != wallet) continue;
      if (_type == _TypeFilter.income && !t.isIncome) continue;
      if (_type == _TypeFilter.expense && t.isIncome) continue;
      if (!f.matchesTransaction(t, store.walletName(t.walletId))) continue;
      entries.add(_Entry(
        t.date,
        GestureDetector(
          onLongPress: () => _deleteTransaction(store, t),
          child: TransactionTile(
            transaction: t,
            walletName: store.walletName(t.walletId),
            onTap: () => openPage(
                context, TransactionDetailScreen(transactionId: t.id!)),
            onDelete: () => _deleteTransaction(store, t),
          ),
        ),
        income: t.isIncome ? t.amount : 0,
        expense: t.isIncome ? 0 : t.amount,
      ));
    }

    // Transfer dan utang/piutang tidak punya kategori, jadi disembunyikan
    // saat filter kategori dipakai.
    final noCategory = f.category == null;

    if (noCategory &&
        (_type == _TypeFilter.all || _type == _TypeFilter.transfer)) {
      for (final t in store.transfers) {
        if (wallet != null && t.fromWalletId != wallet && t.toWalletId != wallet) {
          continue;
        }
        final from = store.walletName(t.fromWalletId);
        final to = store.walletName(t.toWalletId);
        if (!f.matchesDate(t.date)) continue;
        if (!f.matchesText(
            ['transfer', from, to, t.note, ...TransactionFilter.amountTexts(t.amount)])) {
          continue;
        }
        final sign = wallet == null ? '' : (t.fromWalletId == wallet ? '-' : '+');
        final note = t.note.isEmpty ? '' : ' • ${t.note}';
        entries.add(_Entry(
          t.date,
          GestureDetector(
            onLongPress: () =>
                _delete('transfer', () => store.deleteTransfer(t.id)),
            child: RafinCard(
              child: InfoRow(
                icon: Icons.swap_horiz_rounded,
                title: '$from → $to',
                subtitle: 'Transfer • ${Formatters.dateLabel(t.date)}$note',
                trailing: '$sign${Formatters.rupiah(t.amount)}',
              ),
            ),
          ),
        ));
      }
    }

    if (noCategory && _type == _TypeFilter.all) {
      for (final d in store.debts) {
        void addDebtEntry(DateTime date, int? walletId, double amount,
            bool incoming, String label) {
          if (walletId == null || (wallet != null && walletId != wallet)) return;
          final walletName = store.walletName(walletId);
          if (!f.matchesDate(date)) return;
          if (!f.matchesText([
            label,
            d.person,
            walletName,
            ...TransactionFilter.amountTexts(amount),
          ])) {
            return;
          }
          entries.add(_Entry(
            date,
            RafinCard(
              child: InfoRow(
                icon: Icons.handshake_rounded,
                title: '$label: ${d.person}',
                subtitle: '$walletName • ${Formatters.dateLabel(date)}',
                trailing: '${incoming ? '+' : '-'}${Formatters.rupiah(amount)}',
                color: incoming ? AppColors.income : AppColors.expense,
                softColor: incoming ? AppColors.mint : AppColors.expenseSoft,
              ),
            ),
          ));
        }

        addDebtEntry(
            d.createdDate, d.walletId, d.amount, d.isPayable, d.type.label);
        for (final DebtPayment p in d.payments) {
          addDebtEntry(p.date, p.walletId, p.amount, !d.isPayable,
              d.isPayable ? 'Bayar utang' : 'Terima piutang');
        }
      }
    }

    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final entries = _entries(store);
    final id = widget.walletId;

    var income = 0.0;
    var expense = 0.0;
    for (final e in entries) {
      income += e.income;
      expense += e.expense;
    }

    return Scaffold(
      appBar: AppBar(title: Text(id == null ? 'Riwayat' : store.walletName(id))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _filter.query = v),
                  decoration: InputDecoration(
                    hintText: 'Cari nama, kategori, dompet, nominal',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() {
                              _search.clear();
                              _filter.query = '';
                            }),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _FilterButton(
                count: _filter.activeCount,
                onTap: () => _openFilters(store),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ChoiceRow<_TypeFilter>(
            values: _TypeFilter.values,
            selected: _type,
            labelOf: (f) => f.label,
            onSelected: (f) => setState(() => _type = f),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${entries.length} catatan',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (_hasFilter)
                TextButton(
                  onPressed: _resetAll,
                  child: const Text('Reset filter'),
                ),
            ],
          ),
          if (income > 0 || expense > 0) ...[
            Text(
              'Masuk +${Formatters.rupiah(income)} • Keluar -${Formatters.rupiah(expense)}',
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 6),
          const Text(
            'Ketuk transaksi untuk detail dan edit, atau ikon tempat sampah untuk menghapus.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          if (entries.isEmpty)
            EmptyState(
              icon: _hasFilter
                  ? Icons.search_off_rounded
                  : Icons.receipt_long_rounded,
              message: _hasFilter
                  ? 'Tidak ada catatan yang cocok dengan pencarian atau filter.'
                  : 'Belum ada catatan.',
            )
          else
            for (final e in entries) e.child,
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final int count;
  final VoidCallback onTap;
  const _FilterButton({required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: count > 0 ? AppColors.mint : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 52,
          height: 52,
          child: Center(
            child: Badge(
              isLabelVisible: count > 0,
              label: Text('$count'),
              child: const Icon(Icons.tune_rounded,
                  color: AppColors.emeraldDark),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lembar filter: tanggal, kategori, dan dompet.
class _FilterSheet extends StatefulWidget {
  final TransactionFilter initial;
  final bool showWallets;
  final DateTime today;

  const _FilterSheet({
    required this.initial,
    required this.showWallets,
    required this.today,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late final TransactionFilter _f = widget.initial;

  Future<void> _pickPreset(DatePreset p) async {
    if (p != DatePreset.custom) {
      setState(() => _f.setPreset(p, widget.today));
      return;
    }
    final hasCustom = _f.preset == DatePreset.custom && _f.from != null;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: widget.today,
      initialDateRange: hasCustom
          ? DateTimeRange(start: _f.from!, end: _f.to ?? _f.from!)
          : null,
    );
    if (picked != null && mounted) {
      setState(() => _f.setCustom(picked.start, picked.end));
    }
  }

  String _presetLabel(DatePreset p) {
    if (p == DatePreset.custom && _f.preset == DatePreset.custom && _f.from != null) {
      return '${Formatters.dayMonth(_f.from!)} – ${Formatters.dayMonth(_f.to ?? _f.from!)}';
    }
    return p.label;
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final categories = <String>{
      ...expenseCategories,
      ...incomeCategories,
      for (final t in store.transactions) t.category,
    }.toList()
      ..sort();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filter',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _f.setPreset(DatePreset.all, widget.today);
                    _f.category = null;
                    _f.walletId = null;
                  }),
                  child: const Text('Reset'),
                ),
              ],
            ),
            const FieldLabel('Tanggal'),
            ChoiceRow<DatePreset>(
              values: DatePreset.values,
              selected: _f.preset,
              labelOf: _presetLabel,
              onSelected: _pickPreset,
            ),
            const FieldLabel('Kategori'),
            ChoiceRow<String?>(
              values: [null, ...categories],
              selected: _f.category,
              labelOf: (c) => c ?? 'Semua',
              onSelected: (c) => setState(() => _f.category = c),
            ),
            if (widget.showWallets) ...[
              const FieldLabel('Dompet'),
              ChoiceRow<int?>(
                values: [null, for (final w in store.wallets) w.id],
                selected: _f.walletId,
                labelOf: (id) => id == null ? 'Semua' : store.walletName(id),
                onSelected: (id) => setState(() => _f.walletId = id),
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'Transfer dan utang/piutang tidak punya kategori, jadi disembunyikan saat kategori dipilih.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(_f),
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
  }
}
