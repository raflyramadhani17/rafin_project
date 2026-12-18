import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import 'receipt_screen.dart';
import 'transaction_form_screen.dart';

/// Detail satu transaksi, dengan tombol Edit dan Hapus.
class TransactionDetailScreen extends StatefulWidget {
  final int transactionId;
  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  /// Salinan terakhir, supaya halaman tidak berkedip kosong saat menutup
  /// setelah transaksi dihapus.
  TransactionModel? _last;

  Future<void> _delete(TransactionModel t) async {
    final messenger = ScaffoldMessenger.of(context);
    final store = FinanceScope.read(context);
    final yes = await confirmAction(
      context,
      title: 'Hapus transaksi?',
      message:
          '"${t.title}" sebesar ${Formatters.rupiah(t.amount)} akan dihapus dan saldo ${store.walletName(t.walletId)} disesuaikan kembali.',
    );
    if (!yes || !mounted) return;
    store.deleteTransaction(t.id!);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Transaksi dihapus.')));
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final current = store.transactionById(widget.transactionId);
    if (current != null) _last = current;
    final t = current ?? _last;

    if (t == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Transaksi')),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          message: 'Transaksi tidak ditemukan.',
        ),
      );
    }

    final color = t.isIncome ? AppColors.income : AppColors.expense;
    final softColor = t.isIncome ? AppColors.mint : AppColors.expenseSoft;
    final sign = t.isIncome ? '+' : '-';

    String source = 'Dicatat manual';
    if (t.recurringId != null) {
      final r = store.recurringById(t.recurringId!);
      source = r == null
          ? 'Otomatis dari jadwal berulang (jadwal sudah dihapus)'
          : 'Otomatis dari jadwal berulang "${r.title}"';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Transaksi'),
        actions: [
          IconButton(
            tooltip: 'Struk PDF',
            onPressed: () =>
                openPage(context, ReceiptScreen(transactionId: t.id!)),
            icon: const Icon(Icons.receipt_long_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: softColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child:
                      Icon(categoryIcon(t.category), color: color, size: 30),
                ),
                const SizedBox(height: 14),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$sign${Formatters.rupiah(t.amount)}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  t.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _DetailRow(label: 'No. Transaksi', value: t.number),
                _DetailRow(
                    label: 'Jenis',
                    value: t.isIncome ? 'Pemasukan' : 'Pengeluaran'),
                _DetailRow(label: 'Kategori', value: t.category),
                _DetailRow(
                    label: 'Tanggal', value: Formatters.fullDateWithDay(t.date)),
                _DetailRow(label: 'Dompet', value: store.walletName(t.walletId)),
                _DetailRow(label: 'Sumber', value: source, last: !t.hasNote),
                if (t.hasNote)
                  _DetailRow(label: 'Catatan', value: t.note!.trim(), last: true),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () =>
                openPage(context, ReceiptScreen(transactionId: t.id!)),
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: const Text('Lihat Struk PDF'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.emeraldDark,
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: AppColors.emeraldDark),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () =>
                openPage(context, TransactionFormScreen(transaction: t)),
            icon: const Icon(Icons.edit_rounded),
            label: const Text('Edit Transaksi'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _delete(t),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Hapus Transaksi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.expense,
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: AppColors.expense),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool last;

  const _DetailRow({
    required this.label,
    required this.value,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
