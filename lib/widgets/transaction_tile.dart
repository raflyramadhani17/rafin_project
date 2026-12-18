import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/category_icons.dart';
import '../core/utils/formatters.dart';
import '../models/transaction_model.dart';

/// Satu baris transaksi di daftar.
/// Isi [onTap] untuk membuka detail dan [onDelete] untuk menampilkan
/// tombol hapus di kanan.
class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;

  /// Opsional: ditampilkan di baris keterangan.
  final String? walletName;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.walletName,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final color = t.isIncome ? AppColors.income : AppColors.expense;
    final softColor = t.isIncome ? AppColors.mint : AppColors.expenseSoft;
    final sign = t.isIncome ? '+' : '-';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14, 14, onDelete == null ? 14 : 6, 14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: softColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(categoryIcon(t.category), color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        [
                          t.category,
                          Formatters.dateLabel(t.date),
                          if (walletName != null) walletName!,
                          if (t.recurringId != null) 'Otomatis',
                        ].join(' • '),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$sign${Formatters.rupiah(t.amount)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: color,
                  ),
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Hapus transaksi',
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                    constraints:
                        const BoxConstraints(minWidth: 40, minHeight: 40),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 21,
                      color: AppColors.expense,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
