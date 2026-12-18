import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/budget_model.dart';

Color budgetLevelColor(BudgetLevel level) {
  switch (level) {
    case BudgetLevel.safe:
      return AppColors.emerald;
    case BudgetLevel.warning:
      return AppColors.warning;
    case BudgetLevel.exceeded:
      return AppColors.expense;
  }
}

Color budgetLevelSoftColor(BudgetLevel level) {
  switch (level) {
    case BudgetLevel.safe:
      return AppColors.mint;
    case BudgetLevel.warning:
      return AppColors.warningSoft;
    case BudgetLevel.exceeded:
      return AppColors.expenseSoft;
  }
}

String budgetLevelLabel(BudgetLevel level) {
  switch (level) {
    case BudgetLevel.safe:
      return 'Aman';
    case BudgetLevel.warning:
      return 'Hampir habis';
    case BudgetLevel.exceeded:
      return 'Habis / lewat';
  }
}

/// Progress bar penggunaan anggaran; warna mengikuti level.
class BudgetProgressBar extends StatelessWidget {
  final double progress;
  final BudgetLevel level;

  const BudgetProgressBar({
    super.key,
    required this.progress,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 10,
        backgroundColor: AppColors.mint,
        valueColor: AlwaysStoppedAnimation<Color>(budgetLevelColor(level)),
      ),
    );
  }
}

/// Dialog peringatan saat anggaran mencapai 80% atau 100%.
Future<void> showBudgetAlerts(BuildContext context, List<BudgetAlert> alerts) {
  final exceeded = alerts.any((a) => a.level == BudgetLevel.exceeded);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(
        Icons.warning_amber_rounded,
        size: 36,
        color: exceeded ? AppColors.expense : AppColors.warning,
      ),
      title: const Text('Peringatan Anggaran'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final a in alerts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 10,
                      color: budgetLevelColor(a.level),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(a.text)),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Mengerti'),
        ),
      ],
    ),
  );
}
