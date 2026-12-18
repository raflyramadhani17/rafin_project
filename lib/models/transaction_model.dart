enum TransactionType { income, expense }

/// Satu catatan transaksi (pemasukan / pengeluaran).
/// toMap & fromMap dipakai untuk penyimpanan.
class TransactionModel {
  final int? id;
  final String title;
  final String category;
  final double amount;
  final TransactionType type;
  final DateTime date;

  /// Dompet yang saldonya berubah karena transaksi ini.
  final int walletId;

  /// Terisi jika transaksi dibuat otomatis oleh jadwal berulang.
  final int? recurringId;

  /// Catatan tambahan (opsional), ikut tercetak di struk.
  final String? note;

  const TransactionModel({
    this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
    required this.walletId,
    this.recurringId,
    this.note,
  });

  bool get isIncome => type == TransactionType.income;

  bool get hasNote => note != null && note!.trim().isNotEmpty;

  /// Nomor transaksi untuk struk, mis. "RFN-20261211-000123".
  String get number {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return 'RFN-$y$m$d-${(id ?? 0).toString().padLeft(6, '0')}';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'type': type.name,
        'date': date.toIso8601String(),
        'walletId': walletId,
        'recurringId': recurringId,
        'note': note,
      };

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      category: map['category'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.byName(map['type'] as String),
      date: DateTime.parse(map['date'] as String),
      walletId: map['walletId'] as int,
      recurringId: map['recurringId'] as int?,
      note: map['note'] as String?,
    );
  }
}
