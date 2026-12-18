import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Memindahkan saldo antar-dompet.
class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  int? _from;
  int? _to;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final store = FinanceScope.read(context);
    final wallets = store.wallets;
    _from = wallets.first.id;
    _to = wallets.length > 1 ? wallets[1].id : null;
    _date = store.today;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (_from == null || _to == null) {
      showMessage(context, 'Butuh dua dompet untuk transfer.');
      return;
    }
    final ok = runAction(context, () {
      FinanceScope.read(context).addTransfer(
        fromWalletId: _from!,
        toWalletId: _to!,
        amount: RupiahInputFormatter.parse(_amount.text),
        date: _date,
        note: _note.text,
      );
    });
    if (ok) {
      showMessage(context, 'Transfer berhasil dicatat.');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Antar Dompet')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FieldLabel('Dari dompet'),
          WalletPicker(
            selected: _from,
            onSelected: (id) => setState(() => _from = id),
          ),
          const FieldLabel('Ke dompet'),
          WalletPicker(
            selected: _to,
            onSelected: (id) => setState(() => _to = id),
          ),
          const FieldLabel('Nominal'),
          AmountField(controller: _amount),
          const FieldLabel('Tanggal'),
          DateField(
            value: _date,
            firstDate: DateTime(2020),
            lastDate: FinanceScope.of(context).today,
            onChanged: (d) => setState(() => _date = d),
          ),
          const FieldLabel('Catatan (opsional)'),
          TextField(controller: _note),
          const SizedBox(height: 12),
          const Text(
            'Transfer tidak dihitung sebagai pemasukan atau pengeluaran.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: _save, child: const Text('Transfer')),
        ],
      ),
    );
  }
}
