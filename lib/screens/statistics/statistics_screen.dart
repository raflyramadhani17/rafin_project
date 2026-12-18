import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/formatters.dart';
import '../../services/finance_scope.dart';
import '../../services/finance_stats.dart';
import '../../widgets/charts.dart';

/// Statistik keuangan: tren pemasukan/pengeluaran, kategori, dan perbandingan bulan.
class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  StatsPeriod _period = StatsPeriod.month;
  late DateTime _anchor;

  @override
  void initState() {
    super.initState();
    _anchor = FinanceScope.read(context).today;
  }

  void _move(int steps) =>
      setState(() => _anchor = _period.shift(_anchor, steps));

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final stats = FinanceStats(store.transactions);
    final today = store.today;

    final span = _period.spanOf(_anchor);
    final totals = stats.totals(span);
    final categories = stats.expenseByCategory(span);
    final trend = stats.trend(_period, _anchor);
    final canNext = span.end.isBefore(today);

    final thisMonth = StatsPeriod.month.spanOf(today);
    final prevAnchor = StatsPeriod.month.shift(today, -1);
    final prevMonth = StatsPeriod.month.spanOf(prevAnchor);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _PeriodTabs(
            selected: _period,
            onSelected: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                tooltip: 'Sebelumnya',
                onPressed: () => _move(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  _period.titleOf(_anchor),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Berikutnya',
                onPressed: canNext ? () => _move(1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Pemasukan',
                  value: totals.income,
                  icon: Icons.south_west_rounded,
                  color: AppColors.income,
                  softColor: AppColors.mint,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Pengeluaran',
                  value: totals.expense,
                  icon: Icons.north_east_rounded,
                  color: AppColors.expense,
                  softColor: AppColors.expenseSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _NetCard(net: totals.net),
          const SizedBox(height: 16),
          _Section(
            title: 'Pemasukan & Pengeluaran',
            subtitle: 'Ketuk batang untuk memilih periode',
            child: TrendBarChart(
              buckets: trend,
              onSelected: (b) => setState(() => _anchor = b.span.start),
            ),
          ),
          const SizedBox(height: 16),
          _TopCategoryCard(top: categories.isEmpty ? null : categories.first),
          const SizedBox(height: 16),
          _Section(
            title: 'Pengeluaran per Kategori',
            child: categories.isEmpty
                ? const Text(
                    'Belum ada pengeluaran pada periode ini.',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  )
                : Column(
                    children: [
                      DonutChart(
                        items: categories,
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              Formatters.compact(totals.expense),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      for (final c in categories) _CategoryRow(item: c),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          _ComparisonCard(
            current: stats.totals(thisMonth).expense,
            previous: stats.totals(prevMonth).expense,
            currentLabel: Formatters.monthYear(today),
            previousLabel: Formatters.monthYear(prevAnchor),
          ),
          const SizedBox(height: 8),
          const Text(
            'Transfer antar dompet dan utang/piutang tidak dihitung sebagai pemasukan atau pengeluaran.',
            style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onSelected;

  const _PeriodTabs({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final p in StatsPeriod.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(p),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p == selected
                        ? AppColors.emeraldDark
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    p.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: p == selected
                          ? AppColors.white
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _Section({required this.title, this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: const TextStyle(
                  fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;
  final Color softColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.softColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: softColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Formatters.rupiah(value),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NetCard extends StatelessWidget {
  final double net;
  const _NetCard({required this.net});

  @override
  Widget build(BuildContext context) {
    final negative = net < 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Saldo Bersih',
            style: TextStyle(color: Colors.white70, fontSize: 12.5),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '${negative ? '-' : ''}${Formatters.rupiah(net.abs())}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: negative ? const Color(0xFFFCA5A5) : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Pemasukan dikurangi pengeluaran pada periode ini',
            style: TextStyle(color: Colors.white70, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _TopCategoryCard extends StatelessWidget {
  final CategoryTotal? top;
  const _TopCategoryCard({required this.top});

  @override
  Widget build(BuildContext context) {
    final t = top;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: t == null
                  ? AppColors.mint
                  : categoryColor(t.category).withAlpha(40),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              t == null ? Icons.insights_rounded : categoryIcon(t.category),
              color: t == null
                  ? AppColors.emeraldDark
                  : categoryColor(t.category),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kategori pengeluaran terbesar',
                  style: TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 3),
                Text(
                  t == null ? 'Belum ada pengeluaran' : t.category,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (t != null)
                  Text(
                    '${Formatters.rupiah(t.amount)} • ${Formatters.percent(t.share)} dari total pengeluaran',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final CategoryTotal item;
  const _CategoryRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: categoryColor(item.category),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.category,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, fontSize: 13.5),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            Formatters.rupiah(item.amount),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          SizedBox(
            width: 44,
            child: Text(
              Formatters.percent(item.share),
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontSize: 12.5, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  final double current;
  final double previous;
  final String currentLabel;
  final String previousLabel;

  const _ComparisonCard({
    required this.current,
    required this.previous,
    required this.currentLabel,
    required this.previousLabel,
  });

  Widget _bar(String label, double value, Color color, double maxValue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 12.5, color: AppColors.textSecondary)),
            ),
            Text(
              Formatters.rupiah(value),
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: maxValue == 0 ? 0.0 : value / maxValue,
            minHeight: 10,
            backgroundColor: AppColors.mint,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxValue = current > previous ? current : previous;
    final diff = current - previous;

    String message;
    Color messageColor = AppColors.textSecondary;
    IconData icon = Icons.horizontal_rule_rounded;
    if (current == 0 && previous == 0) {
      message = 'Belum ada pengeluaran di kedua bulan.';
    } else if (previous == 0) {
      message = 'Bulan lalu tidak ada pengeluaran.';
      icon = Icons.trending_up_rounded;
      messageColor = AppColors.expense;
    } else if (diff > 0) {
      final pct = (diff / previous * 100).round();
      message = 'Naik $pct% (+${Formatters.rupiah(diff)}) dari bulan lalu';
      icon = Icons.trending_up_rounded;
      messageColor = AppColors.expense;
    } else if (diff < 0) {
      final pct = (-diff / previous * 100).round();
      message = 'Turun $pct% (-${Formatters.rupiah(-diff)}) dari bulan lalu';
      icon = Icons.trending_down_rounded;
      messageColor = AppColors.emeraldDark;
    } else {
      message = 'Sama dengan bulan lalu';
    }

    return _Section(
      title: 'Bulan Ini vs Bulan Lalu',
      subtitle: 'Pengeluaran bulan ini dihitung sampai hari ini',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _bar(currentLabel, current, AppColors.expense, maxValue),
          const SizedBox(height: 12),
          _bar(previousLabel, previous, AppColors.emerald, maxValue),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(icon, size: 20, color: messageColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: messageColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
