import 'package:flutter/material.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../models/debt_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Tambah atau ubah catatan utang / piutang.
class DebtFormScreen extends StatefulWidget {
  final DebtType initialType;
  final DebtModel? debt;

  const DebtFormScreen({
    super.key,
    this.initialType = DebtType.payable,
    this.debt,
  });

  @override
  State<DebtFormScreen> createState() => _DebtFormScreenState();
}

class _DebtFormScreenState extends State<DebtFormScreen> {
  late final TextEditingController _person;
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late DebtType _type;
  late DateTime _created;
  late DateTime _due;
  int? _walletId;

  @override
  void initState() {
    super.initState();
    final store = FinanceScope.read(context);
    final d = widget.debt;
    _person = TextEditingController(text: d?.person ?? '');
    _amount = TextEditingController(
        text: d == null ? '' : RupiahInputFormatter.format(d.amount));
    _note = TextEditingController(text: d?.note ?? '');
    _type = d?.type ?? widget.initialType;
    _created = d?.createdDate ?? store.today;
    _due = d?.dueDate ??
        DateTime(store.today.year, store.today.month, store.today.day + 30);
  }

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final store = FinanceScope.read(context);
    final amount = RupiahInputFormatter.parse(_amount.text);
    final ok = runAction(context, () {
      final d = widget.debt;
      if (d == null) {
        store.addDebt(
          type: _type,
          person: _person.text,
          amount: amount,
          createdDate: _created,
          dueDate: _due,
          note: _note.text,
          walletId: _walletId,
        );
      } else {
        store.updateDebt(
          id: d.id,
          person: _person.text,
          amount: amount,
          dueDate: _due,
          note: _note.text,
        );
      }
    });
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = FinanceScope.of(context).today;
    final editing = widget.debt != null;
    final payable = _type == DebtType.payable;

    return Scaffold(
      appBar: AppBar(
          title: Text(editing ? 'Ubah ${_type.label}' : 'Catat ${_type.label}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          if (!editing) ...[
            const FieldLabel('Jenis'),
            ChoiceRow<DebtType>(
              values: DebtType.values,
              selected: _type,
              labelOf: (t) => t == DebtType.payable
                  ? 'Utang (saya berutang)'
                  : 'Piutang (orang berutang)',
              onSelected: (t) => setState(() => _type = t),
            ),
          ],
          FieldLabel(payable ? 'Saya berutang kepada' : 'Yang berutang kepada saya'),
          TextField(
            controller: _person,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Nama orang / lembaga'),
          ),
          const FieldLabel('Nominal'),
          AmountField(controller: _amount),
          if (!editing) ...[
            const FieldLabel('Tanggal pinjam'),
            DateField(
              value: _created,
              firstDate: DateTime(2020),
              lastDate: today,
              onChanged: (d) => setState(() => _created = d),
            ),
          ],
          const FieldLabel('Jatuh tempo'),
          DateField(
            value: _due,
            firstDate: _created,
            lastDate: DateTime(today.year + 30),
            onChanged: (d) => setState(() => _due = d),
          ),
          if (!editing) ...[
            FieldLabel(payable
                ? 'Uang pinjaman masuk ke dompet'
                : 'Uang pinjaman keluar dari dompet'),
            WalletPicker(
              selected: _walletId,
              noneLabel: 'Hanya catat',
              onSelected: (id) => setState(() => _walletId = id),
            ),
          ],
          const FieldLabel('Catatan (opsional)'),
          TextField(controller: _note),
          const SizedBox(height: 28),
          ElevatedButton(onPressed: _save, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
