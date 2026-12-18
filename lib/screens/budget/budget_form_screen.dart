import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../models/budget_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Form tambah / ubah anggaran. Isi [budget] untuk mengubah.
class BudgetFormScreen extends StatefulWidget {
  final BudgetModel? budget;
  const BudgetFormScreen({super.key, this.budget});

  @override
  State<BudgetFormScreen> createState() => _BudgetFormScreenState();
}

class _BudgetFormScreenState extends State<BudgetFormScreen> {
  final _limit = TextEditingController();
  String? _category;
  bool _categoryChosen = false;

  bool get _isEdit => widget.budget != null;

  @override
  void initState() {
    super.initState();
    final b = widget.budget;
    if (b != null) {
      _category = b.category;
      _categoryChosen = true;
      _limit.text = RupiahInputFormatter.format(b.limit);
    }
  }

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  /// Pilihan yang belum punya anggaran (null = semua pengeluaran).
  List<String?> _options() {
    final store = FinanceScope.of(context);
    final used = store.budgets
        .where((b) => b.id != widget.budget?.id)
        .map((b) => b.category)
        .toSet();
    final all = <String?>[null, ...expenseCategories];
    return all.where((c) => !used.contains(c)).toList();
  }

  void _save() {
    final messenger = ScaffoldMessenger.of(context);
    final ok = runAction(context, () {
      FinanceScope.read(context).saveBudget(
        id: widget.budget?.id,
        category: _category,
        limit: RupiahInputFormatter.parse(_limit.text),
      );
    });
    if (!ok) return;
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Anggaran disimpan.')));
  }

  Future<void> _delete() async {
    final messenger = ScaffoldMessenger.of(context);
    final store = FinanceScope.read(context);
    final b = widget.budget!;
    final yes = await confirmAction(
      context,
      title: 'Hapus anggaran?',
      message:
          'Anggaran ${b.label} akan dihapus. Transaksi tidak ikut terhapus.',
    );
    if (!yes || !mounted) return;
    store.deleteBudget(b.id);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Anggaran dihapus.')));
  }

  @override
  Widget build(BuildContext context) {
    final options = _options();
    // Pilihan pertama yang tersedia dipakai sebagai nilai awal.
    if (!_categoryChosen && options.isNotEmpty) {
      _category = options.first;
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Anggaran' : 'Tambah Anggaran')),
      body: options.isEmpty
          ? const EmptyState(
              icon: Icons.savings_rounded,
              message:
                  'Semua kategori sudah punya anggaran.\nUbah anggaran yang ada dari daftar Anggaran.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
              children: [
                const FieldLabel('Untuk'),
                ChoiceRow<String?>(
                  values: options,
                  selected: _category,
                  labelOf: (c) => c ?? 'Semua Pengeluaran',
                  onSelected: (c) => setState(() {
                    _category = c;
                    _categoryChosen = true;
                  }),
                ),
                const FieldLabel('Batas per bulan'),
                AmountField(controller: _limit),
                const SizedBox(height: 10),
                const Text(
                  'Batas ini berlaku setiap bulan sampai kamu mengubah atau menghapusnya. Peringatan muncul saat pemakaian mencapai 80% dan 100%.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(onPressed: _save, child: const Text('Simpan')),
                if (_isEdit) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Hapus Anggaran'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.expense,
                      minimumSize: const Size.fromHeight(52),
                      side: const BorderSide(color: AppColors.expense),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
