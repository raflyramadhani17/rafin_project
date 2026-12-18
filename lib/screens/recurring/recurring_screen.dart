import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/formatters.dart';
import '../../models/recurring_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import 'recurring_form_screen.dart';

/// Daftar jadwal transaksi otomatis.
class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  String _subtitle(RecurringModel r, String wallet) {
    final progress =
        r.totalCount == null ? '' : ' (${r.doneCount}/${r.totalCount})';
    final status = r.isFinished
        ? 'Selesai'
        : !r.active
            ? 'Dijeda'
            : 'Berikutnya ${Formatters.fullDate(r.nextDate)}';
    return '${r.frequency.label}$progress • $wallet\n$status';
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final items = store.recurring;

    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi Berulang')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => openPage(context, const RecurringFormScreen()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Jadwal'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          const Text(
            'Transaksi dibuat otomatis saat RAFIN dibuka pada atau setelah tanggalnya.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            const EmptyState(
              icon: Icons.event_repeat_rounded,
              message: 'Belum ada jadwal.\nTambahkan gaji, tagihan, atau cicilan.',
            ),
          for (final r in items)
            RafinCard(
              onTap: () => openPage(context, RecurringFormScreen(item: r)),
              child: Column(
                children: [
                  InfoRow(
                    icon: categoryIcon(r.category),
                    title: r.title,
                    subtitle: _subtitle(r, store.walletName(r.walletId)),
                    trailing:
                        '${r.isIncome ? '+' : '-'}${Formatters.rupiah(r.amount)}',
                    color: r.isIncome ? AppColors.income : AppColors.expense,
                    softColor:
                        r.isIncome ? AppColors.mint : AppColors.expenseSoft,
                  ),
                  if (!r.isFinished)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(r.active ? 'Aktif' : 'Dijeda',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(width: 6),
                        Switch(
                          value: r.active,
                          onChanged: (v) => store.setRecurringActive(r.id, v),
                        ),
                      ],
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
