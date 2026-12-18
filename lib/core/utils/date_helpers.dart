/// Membuang jam, menit, dan detik.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Menambah bulan. Tanggal 31 Jan + 1 bulan menjadi 28/29 Feb.
DateTime addMonths(DateTime date, int months) {
  final total = date.month - 1 + months;
  final year = date.year + total ~/ 12;
  final month = total % 12 + 1;
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, date.day > lastDay ? lastDay : date.day);
}
