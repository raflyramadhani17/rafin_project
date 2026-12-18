import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/transaction_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/budget_summary_card.dart';
import '../../widgets/common.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/quick_action.dart';
import '../../widgets/section_header.dart';
import '../../widgets/transaction_tile.dart';
import '../calendar/calendar_screen.dart';
import '../budget/budget_screen.dart';
import '../debts/debts_screen.dart';
import '../statistics/statistics_screen.dart';
import '../recurring/recurring_screen.dart';
import '../transactions/history_screen.dart';
import '../transactions/transaction_detail_screen.dart';
import '../transactions/transaction_form_screen.dart';
import '../transfer/transfer_screen.dart';
import '../wallets/wallets_screen.dart';

/// Halaman utama: sapaan, kartu saldo, menu cepat, anggaran, transaksi terbaru.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final recent = store.transactions.take(5).toList();
    final budget = store.budgetSummary(store.today);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          const _Header(),
          const SizedBox(height: 22),
          BalanceCard(
            balance: store.totalBalance,
            income: store.totalIncome,
            expense: store.totalExpense,
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              QuickAction(
                icon: Icons.south_west_rounded,
                label: 'Pemasukan',
                onTap: () => openPage(context,
                    const TransactionFormScreen(initialType: TransactionType.income)),
              ),
              QuickAction(
                icon: Icons.north_east_rounded,
                label: 'Pengeluaran',
                onTap: () => openPage(context, const TransactionFormScreen()),
              ),
              QuickAction(
                icon: Icons.savings_rounded,
                label: 'Anggaran',
                onTap: () => openPage(context, const BudgetScreen()),
              ),
              QuickAction(
                icon: Icons.bar_chart_rounded,
                label: 'Statistik',
                onTap: () => openPage(context, const StatisticsScreen()),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final menu in const <(IconData, String, Widget)>[
                (Icons.account_balance_wallet_rounded, 'Dompet', WalletsScreen()),
                (Icons.swap_horiz_rounded, 'Transfer', TransferScreen()),
                (Icons.handshake_rounded, 'Utang', DebtsScreen()),
                (Icons.event_repeat_rounded, 'Berulang', RecurringScreen()),
                (Icons.calendar_month_rounded, 'Kalender', CalendarScreen()),
              ])
                Expanded(
                  child: QuickAction(
                    icon: menu.$1,
                    label: menu.$2,
                    onTap: () => openPage(context, menu.$3),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          BudgetSummaryCard(
            spent: budget.spent,
            limit: budget.limit,
            attention: budget.attention,
            onTap: () => openPage(context, const BudgetScreen()),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Transaksi Terbaru',
            actionLabel: 'Lihat semua',
            onAction: () => openPage(context, const HistoryScreen()),
          ),
          const SizedBox(height: 12),
          if (recent.isEmpty)
            const EmptyState(
              icon: Icons.receipt_long_rounded,
              message: 'Belum ada transaksi.',
            ),
          for (final t in recent)
            TransactionTile(
              transaction: t,
              onTap: () => openPage(
                  context, TransactionDetailScreen(transactionId: t.id!)),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final profile = FinanceScope.of(context).profile;
    return Row(
      children: [
        ProfileAvatar(profile: profile),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selamat datang,',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              Text(
                profile.firstName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
