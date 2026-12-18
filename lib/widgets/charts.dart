import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/category_icons.dart';
import '../core/utils/formatters.dart';
import '../services/finance_stats.dart';

const TextStyle _smallText = TextStyle(
  fontSize: 11.5,
  color: AppColors.textSecondary,
);

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: _smallText),
      ],
    );
  }
}

/// Grafik batang pemasukan (hijau) dan pengeluaran (merah) per periode.
/// Ketuk satu kelompok batang untuk memilih periode itu.
class TrendBarChart extends StatelessWidget {
  final List<TrendBucket> buckets;
  final ValueChanged<TrendBucket> onSelected;

  const TrendBarChart({
    super.key,
    required this.buckets,
    required this.onSelected,
  });

  static const double _plotHeight = 130;

  @override
  Widget build(BuildContext context) {
    var maxValue = 0.0;
    for (final b in buckets) {
      maxValue = math.max(maxValue, math.max(b.income, b.expense));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _LegendDot(color: AppColors.income, label: 'Pemasukan'),
            _LegendDot(color: AppColors.expense, label: 'Pengeluaran'),
          ],
        ),
        const SizedBox(height: 12),
        if (maxValue == 0)
          const SizedBox(
            height: _plotHeight,
            child: Center(
              child: Text(
                'Belum ada transaksi pada rentang ini.',
                style: _smallText,
              ),
            ),
          )
        else ...[
          Text('Tertinggi ${Formatters.compact(maxValue)}', style: _smallText),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final b in buckets)
                Expanded(
                  child: _BarGroup(
                    bucket: b,
                    maxValue: maxValue,
                    onTap: () => onSelected(b),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _BarGroup extends StatelessWidget {
  final TrendBucket bucket;
  final double maxValue;
  final VoidCallback onTap;

  const _BarGroup({
    required this.bucket,
    required this.maxValue,
    required this.onTap,
  });

  double _height(double value) {
    if (value <= 0) return 0;
    return math.max(3.0, value / maxValue * TrendBarChart._plotHeight);
  }

  Widget _bar(double value, Color color) {
    return Container(
      width: 11,
      height: _height(value),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = bucket.selected;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.mintSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: selected ? Border.all(color: AppColors.mint) : null,
        ),
        child: Column(
          children: [
            SizedBox(
              height: TrendBarChart._plotHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _bar(bucket.income, AppColors.income),
                  const SizedBox(width: 3),
                  _bar(bucket.expense, AppColors.expense),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              bucket.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected
                    ? AppColors.darkGreen
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grafik donat pengeluaran per kategori. [center] tampil di tengah lingkaran.
class DonutChart extends StatelessWidget {
  final List<CategoryTotal> items;
  final double size;
  final Widget? center;

  const DonutChart({
    super.key,
    required this.items,
    this.size = 170,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _DonutPainter(items),
          ),
          if (center != null) center!,
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<CategoryTotal> items;
  _DonutPainter(this.items);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.17;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    paint.color = AppColors.mint;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint);

    const gap = 0.03; // celah kecil antar-irisan (radian)
    var start = -math.pi / 2;
    for (final item in items) {
      final sweep = item.share * 2 * math.pi;
      final drawn = items.length > 1 && sweep > gap * 2 ? sweep - gap : sweep;
      paint.color = categoryColor(item.category);
      canvas.drawArc(rect, start + (sweep - drawn) / 2, drawn, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}
