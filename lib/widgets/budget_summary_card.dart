import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatters.dart';
import '../models/budget_model.dart';
import 'budget_widgets.dart';

/// Ringkasan anggaran bulanan dengan progress bar.
/// Jika [limit] belum diisi, kartu mengajak pengguna membuat anggaran.
class BudgetSummaryCard extends StatelessWidget {
  final double spent;
  final double limit;

  /// Jumlah anggaran yang sudah mencapai 80% ke atas.
  final int attention;
  final VoidCallback? onTap;

  const BudgetSummaryCard({
    super.key,
    required this.spent,
    required this.limit,
    this.attention = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = BudgetStatus(BudgetModel(id: 0, limit: limit), spent);
    final level = status.level;
    final remaining = status.remaining;

    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Anggaran Bulan Ini',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const Spacer(),
                  if (limit > 0)
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: budgetLevelSoftColor(level),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${status.percent}%',
                        style: TextStyle(
                          color: level == BudgetLevel.safe
                              ? AppColors.darkGreen
                              : budgetLevelColor(level),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    )
                  else
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textSecondary),
                ],
              ),
              const SizedBox(height: 12),
              if (limit <= 0) ...[
                const Text(
                  'Belum ada anggaran. Ketuk untuk membuat batas pengeluaran bulanan.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ] else ...[
                BudgetProgressBar(progress: status.progress, level: level),
                const SizedBox(height: 10),
                Text(
                  '${Formatters.rupiah(spent)} dari ${Formatters.rupiah(limit)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  remaining >= 0
                      ? 'Sisa ${Formatters.rupiah(remaining)}'
                      : 'Melebihi ${Formatters.rupiah(-remaining)}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: remaining >= 0
                        ? AppColors.darkGreen
                        : AppColors.expense,
                  ),
                ),
                if (attention > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 16, color: AppColors.warning),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$attention anggaran sudah mencapai 80% atau lebih',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.warningDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
