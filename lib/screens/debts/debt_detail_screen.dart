import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../models/debt_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';
import 'debt_form_screen.dart';

/// Rincian satu utang / piutang beserta riwayat pembayarannya.
class DebtDetailScreen extends StatelessWidget {
  final int debtId;
  const DebtDetailScreen({super.key, required this.debtId});

  Future<void> _delete(BuildContext context) async {
    final store = FinanceScope.read(context);
    final navigator = Navigator.of(context);
    final yes = await confirmAction(
      context,
      title: 'Hapus catatan?',
      message:
          'Riwayat pembayaran ikut terhapus dan saldo dompet disesuaikan kembali.',
    );
    if (!yes) return;
    navigator.pop();
    store.deleteDebt(debtId);
  }

  Future<void> _deletePayment(BuildContext context, int paymentId) async {
    final store = FinanceScope.read(context);
    final yes = await confirmAction(
      context,
      title: 'Hapus pembayaran?',
      message: 'Sisa tagihan dan saldo dompet disesuaikan kembali.',
    );
    if (yes) store.deleteDebtPayment(debtId, paymentId);
  }

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final d = store.debtById(debtId);
    if (d == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(
        title: Text(d.person),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            onPressed: () => openPage(context, DebtFormScreen(debt: d)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Hapus',
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          RafinCard(
            child: Column(
              children: [
                _line('Jenis',
                    d.isPayable ? 'Utang saya' : 'Piutang (berutang ke saya)'),
                _line('Status',
                    '${d.status.label}${d.isOverdue(store.today) ? ' • Terlambat' : ''}'),
                _line('Nominal', Formatters.rupiah(d.amount)),
                _line('Sudah dibayar', Formatters.rupiah(d.paidAmount)),
                _line('Sisa', Formatters.rupiah(d.remaining)),
                _line('Tanggal pinjam', Formatters.fullDate(d.createdDate)),
                _line('Jatuh tempo', Formatters.fullDate(d.dueDate)),
                if (d.note.isNotEmpty) _line('Catatan', d.note),
              ],
            ),
          ),
          if (d.status != DebtStatus.paid) ...[
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () =>
                  openPage(context, DebtPaymentScreen(debtId: debtId)),
              child: Text(d.isPayable ? 'Bayar utang' : 'Terima pembayaran'),
            ),
          ],
          const FieldLabel('Riwayat pembayaran'),
          if (d.payments.isEmpty)
            const Text('Belum ada pembayaran.',
                style: TextStyle(color: AppColors.textSecondary)),
          for (final p in d.payments)
            RafinCard(
              child: Row(
                children: [
                  Expanded(
                    child: InfoRow(
                      icon: Icons.payments_rounded,
                      title: Formatters.rupiah(p.amount),
                      subtitle:
                          '${Formatters.fullDate(p.date)} • ${p.walletId == null ? 'Hanya dicatat' : store.walletName(p.walletId!)}',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus pembayaran',
                    onPressed: () => _deletePayment(context, p.id),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Form pembayaran penuh atau sebagian.
class DebtPaymentScreen extends StatefulWidget {
  final int debtId;
  const DebtPaymentScreen({super.key, required this.debtId});

  @override
  State<DebtPaymentScreen> createState() => _DebtPaymentScreenState();
}

class _DebtPaymentScreenState extends State<DebtPaymentScreen> {
  late final TextEditingController _amount;
  late DateTime _date;
  int? _walletId;

  @override
  void initState() {
    super.initState();
    final store = FinanceScope.read(context);
    final debt = store.debtById(widget.debtId)!;
    // Diisi sisa tagihan; ubah jika membayar sebagian.
    _amount = TextEditingController(
        text: RupiahInputFormatter.format(debt.remaining));
    _date = store.today;
    _walletId = store.wallets.first.id;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final ok = runAction(context, () {
      FinanceScope.read(context).addDebtPayment(
        debtId: widget.debtId,
        amount: RupiahInputFormatter.parse(_amount.text),
        date: _date,
        walletId: _walletId,
      );
    });
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final debt = store.debtById(widget.debtId);
    if (debt == null) return const Scaffold();

    return Scaffold(
      appBar: AppBar(title: const Text('Catat Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FieldLabel('Nominal dibayar'),
          AmountField(controller: _amount),
          const FieldLabel('Tanggal bayar'),
          DateField(
            value: _date,
            firstDate: debt.createdDate,
            lastDate: store.today,
            onChanged: (d) => setState(() => _date = d),
          ),
          FieldLabel(debt.isPayable ? 'Bayar dari dompet' : 'Terima ke dompet'),
          WalletPicker(
            selected: _walletId,
            noneLabel: 'Hanya catat',
            onSelected: (id) => setState(() => _walletId = id),
          ),
          const SizedBox(height: 28),
          ElevatedButton(onPressed: _save, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
