/// Perpindahan saldo antar-dompet. Sengaja dipisah dari TransactionModel
/// supaya tidak terhitung sebagai pemasukan maupun pengeluaran.
class TransferModel {
  final int id;
  final int fromWalletId;
  final int toWalletId;
  final double amount;
  final DateTime date;
  final String note;

  const TransferModel({
    required this.id,
    required this.fromWalletId,
    required this.toWalletId,
    required this.amount,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fromWalletId': fromWalletId,
        'toWalletId': toWalletId,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory TransferModel.fromMap(Map<String, dynamic> map) => TransferModel(
        id: map['id'] as int,
        fromWalletId: map['fromWalletId'] as int,
        toWalletId: map['toWalletId'] as int,
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        note: map['note'] as String? ?? '',
      );
}
