import 'package:flutter/material.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../models/budget_model.dart';
import '../../models/transaction_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/budget_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Form tambah pemasukan / pengeluaran.
/// Isi [transaction] untuk mengubah transaksi yang sudah ada.
class TransactionFormScreen extends StatefulWidget {
  final TransactionType initialType;
  final TransactionModel? transaction;

  const TransactionFormScreen({
    super.key,
    this.initialType = TransactionType.expense,
    this.transaction,
  });

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late TransactionType _type;
  late String _category;
  late int? _walletId;
  late DateTime _date;

  bool get _isEdit => widget.transaction != null;

  List<String> get _categories {
    final base =
        _type == TransactionType.income ? incomeCategories : expenseCategories;
    final t = widget.transaction;
    // Kategori lama yang tidak ada di daftar tetap bisa dipilih saat edit.
    if (t != null && t.type == _type && !base.contains(t.category)) {
      return [...base, t.category];
    }
    return base;
  }

  @override
  void initState() {
    super.initState();
    final store = FinanceScope.read(context);
    final t = widget.transaction;
    if (t == null) {
      _type = widget.initialType;
      _category = _categories.first;
      _walletId = store.wallets.first.id;
      _date = store.today;
    } else {
      _type = t.type;
      _category = t.category;
      _walletId = t.walletId;
      _date = t.date;
      _title.text = t.title;
      _amount.text = RupiahInputFormatter.format(t.amount);
      _note.text = t.note ?? '';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final store = FinanceScope.read(context);
    var alerts = <BudgetAlert>[];

    final ok = runAction(context, () {
      final amount = RupiahInputFormatter.parse(_amount.text);
      final t = widget.transaction;
      if (t == null) {
        alerts = store.addTransaction(
          title: _title.text,
          category: _category,
          amount: amount,
          type: _type,
          date: _date,
          walletId: _walletId!,
          note: _note.text,
        );
      } else {
        alerts = store.updateTransaction(
          id: t.id!,
          title: _title.text,
          category: _category,
          amount: amount,
          type: _type,
          date: _date,
          walletId: _walletId!,
          note: _note.text,
        );
      }
    });
    if (!ok) return;

    if (alerts.isNotEmpty) await showBudgetAlerts(context, alerts);
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(_isEdit ? 'Transaksi diperbarui.' : 'Transaksi disimpan.'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Transaksi' : 'Tambah Transaksi'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FieldLabel('Jenis'),
          ChoiceRow<TransactionType>(
            values: TransactionType.values,
            selected: _type,
            labelOf: (t) =>
                t == TransactionType.income ? 'Pemasukan' : 'Pengeluaran',
            onSelected: (t) => setState(() {
              _type = t;
              _category = _categories.first;
            }),
          ),
          const FieldLabel('Nominal'),
          AmountField(controller: _amount),
          const FieldLabel('Keterangan (opsional)'),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Mis. Makan siang'),
          ),
          const FieldLabel('Kategori'),
          ChoiceRow<String>(
            values: _categories,
            selected: _category,
            labelOf: (c) => c,
            onSelected: (c) => setState(() => _category = c),
          ),
          const FieldLabel('Dompet'),
          WalletPicker(
            selected: _walletId,
            onSelected: (id) => setState(() => _walletId = id),
          ),
          const FieldLabel('Tanggal'),
          DateField(
            value: _date,
            firstDate: DateTime(2020),
            lastDate: FinanceScope.of(context).today,
            onChanged: (d) => setState(() => _date = d),
          ),
          const FieldLabel('Catatan (opsional)'),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Mis. Dibayar patungan bertiga',
            ),
          ),
          const SizedBox(height: 28),
          ElevatedButton(
            onPressed: _save,
            child: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}
