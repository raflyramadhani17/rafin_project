import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/formatters.dart';
import '../../models/budget_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/budget_widgets.dart';
import '../../widgets/common.dart';
import '../../widgets/section_header.dart';
import 'budget_form_screen.dart';

/// Anggaran bulanan: total dan per kategori, lengkap dengan progress dan peringatan.
class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final today = FinanceScope.read(context).today;
    _month = DateTime(today.year, today.month, 1);
  }

  void _shift(int steps) => setState(
      () => _month = DateTime(_month.year, _month.month + steps, 1));

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final today = store.today;
    final canNext = _month.isBefore(DateTime(today.year, today.month, 1));

    final statuses = store.budgetStatuses(_month);
    final overall = statuses.where((s) => s.budget.isOverall).toList();
    final categories = statuses.where((s) => !s.budget.isOverall).toList();
    final alerts = statuses.where((s) => s.level != BudgetLevel.safe).toList()
      ..sort((a, b) => b.level.index.compareTo(a.level.index));

    return Scaffold(
      appBar: AppBar(title: const Text('Anggaran Bulanan')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => openPage(context, const BudgetFormScreen()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Anggaran'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: () => _shift(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  Formatters.monthYear(_month),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
              IconButton(
                tooltip: 'Bulan berikutnya',
                onPressed: canNext ? () => _shift(1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (statuses.isEmpty)
            const EmptyState(
              icon: Icons.savings_rounded,
              message:
                  'Belum ada anggaran.\nTekan tombol Anggaran untuk membuat batas pengeluaran bulanan, untuk semua pengeluaran atau per kategori.',
            )
          else ...[
            if (alerts.isNotEmpty) ...[
              _AlertBanner(alerts: alerts),
              const SizedBox(height: 14),
            ],
            for (final s in overall)
              _BudgetCard(
                status: s,
                onTap: () =>
                    openPage(context, BudgetFormScreen(budget: s.budget)),
              ),
            if (categories.isNotEmpty) ...[
              const SizedBox(height: 10),
              const SectionHeader(title: 'Per Kategori'),
              const SizedBox(height: 12),
              for (final s in categories)
                _BudgetCard(
                  status: s,
                  onTap: () =>
                      openPage(context, BudgetFormScreen(budget: s.budget)),
                ),
            ],
            const SizedBox(height: 4),
            const Text(
              'Ketuk anggaran untuk mengubah atau menghapus. Batas berlaku setiap bulan dan terhitung otomatis dari transaksi pengeluaran.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  final List<BudgetStatus> alerts;
  const _AlertBanner({required this.alerts});

  @override
  Widget build(BuildContext context) {
    final exceeded = alerts.any((s) => s.level == BudgetLevel.exceeded);
    final soft = exceeded ? AppColors.expenseSoft : AppColors.warningSoft;
    final strong = exceeded ? AppColors.expense : AppColors.warningDark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: strong, size: 20),
              const SizedBox(width: 8),
              Text(
                'Perlu perhatian',
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: strong, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final s in alerts)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• ${s.title} ${s.statement}.',
                style: TextStyle(fontSize: 12.5, height: 1.4, color: strong),
              ),
            ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final BudgetStatus status;
  final VoidCallback onTap;

  const _BudgetCard({required this.status, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final b = status.budget;
    final level = status.level;
    final color = budgetLevelColor(level);
    final remaining = status.remaining;

    return RafinCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  b.isOverall
                      ? Icons.savings_rounded
                      : categoryIcon(b.category!),
                  color: AppColors.emeraldDark,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  b.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: budgetLevelSoftColor(level),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${status.percent}% • ${budgetLevelLabel(level)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: level == BudgetLevel.safe
                        ? AppColors.darkGreen
                        : color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BudgetProgressBar(progress: status.progress, level: level),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Terpakai ${Formatters.rupiah(status.spent)}',
                  style: const TextStyle(
                      fontSize: 12.5, color: AppColors.textSecondary),
                ),
              ),
              Text(
                'dari ${Formatters.rupiah(status.limit)}',
                style: const TextStyle(
                    fontSize: 12.5, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            remaining >= 0
                ? 'Sisa ${Formatters.rupiah(remaining)}'
                : 'Melebihi ${Formatters.rupiah(-remaining)}',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: remaining >= 0 ? AppColors.darkGreen : AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }
}
