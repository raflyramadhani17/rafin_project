enum CalendarEventStatus {
  recorded('Tercatat'),
  scheduled('Terjadwal'),
  due('Jatuh tempo');

  final String label;
  const CalendarEventStatus(this.label);
}

/// Satu agenda keuangan pada tanggal tertentu.
class CalendarEvent {
  final DateTime date;
  final String title;
  final String category;
  final double amount;

  /// true = uang masuk, false = uang keluar.
  final bool isIncome;
  final CalendarEventStatus status;

  const CalendarEvent({
    required this.date,
    required this.title,
    required this.category,
    required this.amount,
    required this.isIncome,
    required this.status,
  });
}
