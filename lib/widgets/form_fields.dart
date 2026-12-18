import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../core/utils/rupiah_input_formatter.dart';
import '../models/wallet_model.dart';
import '../services/finance_scope.dart';

/// Judul kecil di atas sebuah isian.
class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 13.5,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class AmountField extends StatelessWidget {
  final TextEditingController controller;
  const AmountField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [RupiahInputFormatter()],
      decoration: const InputDecoration(prefixText: 'Rp ', hintText: '0'),
    );
  }
}

/// Pilihan tunggal berbentuk chip.
class ChoiceRow<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  const ChoiceRow({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(labelOf(v)),
            selected: v == selected,
            selectedColor: AppColors.mint,
            backgroundColor: AppColors.white,
            side: const BorderSide(color: AppColors.border),
            onSelected: (_) => onSelected(v),
          ),
      ],
    );
  }
}

/// Memilih dompet, lengkap dengan saldonya.
/// Isi [noneLabel] untuk menambah pilihan "tanpa dompet".
class WalletPicker extends StatelessWidget {
  final int? selected;
  final String? noneLabel;
  final ValueChanged<int?> onSelected;

  const WalletPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.noneLabel,
  });

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final ids = <int?>[
      if (noneLabel != null) null,
      for (final WalletModel w in store.wallets) w.id,
    ];
    return ChoiceRow<int?>(
      values: ids,
      selected: selected,
      labelOf: (id) => id == null
          ? noneLabel!
          : '${store.walletName(id)} • ${Formatters.rupiah(store.balanceOf(id))}',
      onSelected: onSelected,
    );
  }
}

class DateField extends StatelessWidget {
  final DateTime value;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onChanged;

  const DateField({
    super.key,
    required this.value,
    required this.firstDate,
    required this.lastDate,
    required this.onChanged,
  });

  Future<void> _pick(BuildContext context) async {
    // showDatePicker mensyaratkan tanggal awal berada di dalam rentang.
    final first = value.isBefore(firstDate) ? value : firstDate;
    final last = value.isAfter(lastDate) ? value : lastDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: value,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(16),
      child: InputDecorator(
        decoration: const InputDecoration(
          suffixIcon: Icon(Icons.calendar_today_rounded, size: 20),
        ),
        child: Text(Formatters.fullDate(value)),
      ),
    );
  }
}
