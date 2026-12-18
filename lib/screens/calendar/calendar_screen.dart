import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/category_icons.dart';
import '../../core/utils/formatters.dart';
import '../../models/calendar_event.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/section_header.dart';

const Color _dueColor = Color(0xFFF59E0B);

Color _dotColor(CalendarEvent e) {
  if (e.status == CalendarEventStatus.due) return _dueColor;
  return e.isIncome ? AppColors.income : AppColors.expense;
}

/// Kalender bulanan: transaksi tercatat, jadwal, dan jatuh tempo.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = FinanceScope.read(context).today;
    _month = DateTime(_selected.year, _selected.month);
  }

  void _shift(int delta) {
    final today = FinanceScope.read(context).today;
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      final isCurrent =
          _month.year == today.year && _month.month == today.month;
      _selected = isCurrent ? today : _month;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final events = store.eventsForMonth(_month);
    final selected = events[_selected] ?? const <CalendarEvent>[];

    // Ringkasan hanya untuk yang belum terjadi (jadwal & jatuh tempo).
    var incoming = 0.0;
    var outgoing = 0.0;
    for (final list in events.values) {
      for (final e in list) {
        if (e.status == CalendarEventStatus.recorded) continue;
        if (e.isIncome) {
          incoming += e.amount;
        } else {
          outgoing += e.amount;
        }
      }
    }

    // Minggu dimulai dari Senin.
    final leading = _month.weekday - 1;
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final cells = ((leading + days) / 7).ceil() * 7;

    return Scaffold(
      appBar: AppBar(title: const Text('Kalender Keuangan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          RafinCard(
            child: Column(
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
                            fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Bulan berikutnya',
                      onPressed: () => _shift(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                Row(
                  children: [
                    for (final d in const [
                      'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'
                    ])
                      Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 0.85,
                  children: [
                    for (var i = 0; i < cells; i++)
                      if (i < leading || i >= leading + days)
                        const SizedBox.shrink()
                      else
                        _dayCell(
                          DateTime(
                              _month.year, _month.month, i - leading + 1),
                          store.today,
                          events,
                        ),
                  ],
                ),
                const SizedBox(height: 8),
                const Wrap(
                  spacing: 14,
                  children: [
                    _Legend(AppColors.income, 'Pemasukan'),
                    _Legend(AppColors.expense, 'Pengeluaran'),
                    _Legend(_dueColor, 'Jatuh tempo'),
                  ],
                ),
              ],
            ),
          ),
          RafinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Belum terjadi di bulan ini',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text('Akan masuk: ${Formatters.rupiah(incoming)}',
                    style: const TextStyle(color: AppColors.emeraldDark)),
                Text('Akan keluar: ${Formatters.rupiah(outgoing)}',
                    style: const TextStyle(color: AppColors.expense)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionHeader(title: Formatters.fullDate(_selected)),
          const SizedBox(height: 12),
          if (selected.isEmpty)
            const EmptyState(
              icon: Icons.event_available_rounded,
              message: 'Tidak ada agenda keuangan pada tanggal ini.',
            ),
          for (final e in selected)
            RafinCard(
              child: InfoRow(
                icon: categoryIcon(e.category),
                title: e.title,
                subtitle: '${e.category} • ${e.status.label}',
                trailing:
                    '${e.isIncome ? '+' : '-'}${Formatters.rupiah(e.amount)}',
                color: e.isIncome ? AppColors.income : AppColors.expense,
                softColor: e.isIncome ? AppColors.mint : AppColors.expenseSoft,
              ),
            ),
        ],
      ),
    );
  }

  Widget _dayCell(
    DateTime day,
    DateTime today,
    Map<DateTime, List<CalendarEvent>> events,
  ) {
    final isSelected = day == _selected;
    final colors =
        (events[day] ?? const <CalendarEvent>[]).map(_dotColor).toSet();

    return InkWell(
      onTap: () => setState(() => _selected = day),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.emeraldDark : null,
          borderRadius: BorderRadius.circular(12),
          border: day == today
              ? Border.all(color: AppColors.emeraldDark)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final c in colors)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.white : c,
                      shape: BoxShape.circle,
                    ),
                  ),
                if (colors.isEmpty) const SizedBox(height: 5),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend(this.color, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label,
            style:
                const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
