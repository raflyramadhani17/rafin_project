import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../models/recurring_model.dart';
import '../../models/transaction_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Tambah atau ubah jadwal transaksi berulang.
class RecurringFormScreen extends StatefulWidget {
  final RecurringModel? item;
  const RecurringFormScreen({super.key, this.item});

  @override
  State<RecurringFormScreen> createState() => _RecurringFormScreenState();
}

class _RecurringFormScreenState extends State<RecurringFormScreen> {
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _count;
  late TransactionType _type;
  late String _category;
  late Frequency _frequency;
  late DateTime _next;
  int? _walletId;

  List<String> get _categories =>
      _type == TransactionType.income ? incomeCategories : expenseCategories;

  @override
  void initState() {
    super.initState();
    final store = FinanceScope.read(context);
    final r = widget.item;
    _title = TextEditingController(text: r?.title ?? '');
    _amount = TextEditingController(
        text: r == null ? '' : RupiahInputFormatter.format(r.amount));
    _count = TextEditingController(text: r?.totalCount?.toString() ?? '');
    _type = r?.type ?? TransactionType.expense;
    _category = r?.category ?? 'Tagihan';
    _frequency = r?.frequency ?? Frequency.monthly;
    _next = r?.nextDate ?? store.today;
    _walletId = r?.walletId ?? store.wallets.first.id;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _count.dispose();
    super.dispose();
  }

  void _save() {
    final countText = _count.text.trim();
    final count = countText.isEmpty ? null : int.tryParse(countText);
    if (countText.isNotEmpty && count == null) {
      showMessage(context, 'Jumlah kejadian harus berupa angka.');
      return;
    }
    final ok = runAction(context, () {
      FinanceScope.read(context).saveRecurring(
        id: widget.item?.id,
        title: _title.text,
        category: _category,
        amount: RupiahInputFormatter.parse(_amount.text),
        type: _type,
        walletId: _walletId!,
        frequency: _frequency,
        nextDate: _next,
        totalCount: count,
      );
    });
    if (ok) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final store = FinanceScope.read(context);
    final yes = await confirmAction(
      context,
      title: 'Hapus jadwal?',
      message: 'Transaksi yang sudah tercatat tetap tersimpan.',
    );
    if (!yes || !mounted) return;
    Navigator.of(context).pop();
    store.deleteRecurring(widget.item!.id);
  }

  @override
  Widget build(BuildContext context) {
    final today = FinanceScope.of(context).today;
    final editing = widget.item != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Ubah Jadwal' : 'Jadwal Baru'),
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
          const FieldLabel('Nama'),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration:
                const InputDecoration(hintText: 'Mis. Gaji, Cicilan Motor'),
          ),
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
          const FieldLabel('Kategori'),
          ChoiceRow<String>(
            values: _categories,
            selected: _category,
            labelOf: (c) => c,
            onSelected: (c) => setState(() => _category = c),
          ),
          const FieldLabel('Nominal'),
          AmountField(controller: _amount),
          const FieldLabel('Dompet'),
          WalletPicker(
            selected: _walletId,
            onSelected: (id) => setState(() => _walletId = id),
          ),
          const FieldLabel('Diulang'),
          ChoiceRow<Frequency>(
            values: Frequency.values,
            selected: _frequency,
            labelOf: (f) => f.label,
            onSelected: (f) => setState(() => _frequency = f),
          ),
          const FieldLabel('Tanggal berikutnya'),
          DateField(
            value: _next,
            firstDate: DateTime(today.year - 1, today.month, today.day),
            lastDate: DateTime(today.year + 10),
            onChanged: (d) => setState(() => _next = d),
          ),
          const SizedBox(height: 6),
          const Text(
            'Jika tanggalnya hari ini atau sudah lewat, transaksi langsung dicatat.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const FieldLabel('Jumlah kejadian (kosong = terus berulang)'),
          TextField(
            controller: _count,
            keyboardType: TextInputType.number,
            decoration:
                const InputDecoration(hintText: 'Mis. 12 untuk cicilan 12x'),
          ),
          const SizedBox(height: 28),
          ElevatedButton(onPressed: _save, child: const Text('Simpan')),
        ],
      ),
    );
  }
}
