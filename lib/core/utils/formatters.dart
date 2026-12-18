import 'package:intl/intl.dart';

/// Fungsi bantu untuk menampilkan angka dan tanggal.
class Formatters {
  Formatters._();

  /// 1500000 -> "Rp 1.500.000"
  static String rupiah(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  static const List<String> _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static const List<String> _bulanPanjang = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  /// "12 Okt 2026"
  static String fullDate(DateTime d) =>
      '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  /// "Oktober 2026"
  static String monthYear(DateTime d) =>
      '${_bulanPanjang[d.month - 1]} ${d.year}';

  static const List<String> _hari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
  ];

  /// "Senin", "Selasa", ...
  static String weekday(DateTime d) => _hari[d.weekday - 1];

  /// "Kamis, 10 Des 2026"
  static String fullDateWithDay(DateTime d) => '${weekday(d)}, ${fullDate(d)}';

  /// "10 Des"
  static String dayMonth(DateTime d) => '${d.day} ${_bulan[d.month - 1]}';

  /// "Des"
  static String monthShort(DateTime d) => _bulan[d.month - 1];

  /// Angka singkat untuk sumbu grafik: 1500000 -> "1,5 jt", 250000 -> "250 rb".
  static String compact(num value) {
    final v = value.abs();
    String format(double x, String unit) {
      final text = x.toStringAsFixed(1);
      final trimmed = text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
      return '${trimmed.replaceAll('.', ',')} $unit';
    }

    if (v >= 1000000000) return format(v / 1000000000, 'M');
    if (v >= 1000000) return format(v / 1000000, 'jt');
    if (v >= 1000) return format(v / 1000, 'rb');
    return v.round().toString();
  }

  /// 0.256 -> "26%". Nilai kecil di atas nol ditulis "<1%".
  static String percent(double fraction) {
    final p = fraction * 100;
    if (p > 0 && p < 1) return '<1%';
    return '${p.round()}%';
  }

  /// "Hari ini", "Kemarin", atau "12 Okt".
  static String dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;

    if (diff == 0) return 'Hari ini';
    if (diff == 1) return 'Kemarin';
    return '${date.day} ${_bulan[date.month - 1]}';
  }
}
