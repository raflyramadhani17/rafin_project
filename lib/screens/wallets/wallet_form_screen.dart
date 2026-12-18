import 'package:flutter/material.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../models/wallet_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Tambah atau ubah dompet.
class WalletFormScreen extends StatefulWidget {
  final WalletModel? wallet;
  const WalletFormScreen({super.key, this.wallet});

  @override
  State<WalletFormScreen> createState() => _WalletFormScreenState();
}

class _WalletFormScreenState extends State<WalletFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _initial;
  late WalletType _type;

  @override
  void initState() {
    super.initState();
    final w = widget.wallet;
    _name = TextEditingController(text: w?.name ?? '');
    _initial = TextEditingController(
        text: w == null ? '' : RupiahInputFormatter.format(w.initialBalance));
    _type = w?.type ?? WalletType.cash;
  }

  @override
  void dispose() {
    _name.dispose();
    _initial.dispose();
    super.dispose();
  }

  void _save() {
    final ok = runAction(context, () {
      FinanceScope.read(context).saveWallet(
        id: widget.wallet?.id,
        name: _name.text,
        type: _type,
        initialBalance: RupiahInputFormatter.parse(_initial.text),
      );
    });
    if (ok) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final yes = await confirmAction(
      context,
      title: 'Hapus dompet?',
      message: 'Dompet "${widget.wallet!.name}" akan dihapus.',
    );
    if (!yes || !mounted) return;
    final ok = runAction(context,
        () => FinanceScope.read(context).deleteWallet(widget.wallet!.id));
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.wallet != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Ubah Dompet' : 'Tambah Dompet'),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Hapus',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FieldLabel('Nama dompet'),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Mis. Bank Jambi, DANA'),
          ),
          const FieldLabel('Jenis'),
          ChoiceRow<WalletType>(
            values: WalletType.values,
            selected: _type,
            labelOf: (t) => t.label,
            onSelected: (t) => setState(() => _type = t),
          ),
          const FieldLabel('Saldo awal'),
          AmountField(controller: _initial),
          const SizedBox(height: 28),
          ElevatedButton(onPressed: _save, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
