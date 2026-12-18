enum DebtType {
  /// Saya berutang kepada orang lain.
  payable('Utang'),

  /// Orang lain berutang kepada saya.
  receivable('Piutang');

  final String label;
  const DebtType(this.label);
}

enum DebtStatus {
  unpaid('Belum dibayar'),
  partial('Dibayar sebagian'),
  paid('Lunas');

  final String label;
  const DebtStatus(this.label);
}

/// Satu kali pembayaran (cicilan) utang atau piutang.
class DebtPayment {
  final int id;
  final double amount;
  final DateTime date;

  /// null = hanya dicatat, saldo dompet tidak berubah.
  final int? walletId;

  const DebtPayment({
    required this.id,
    required this.amount,
    required this.date,
    this.walletId,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'date': date.toIso8601String(),
        'walletId': walletId,
      };

  factory DebtPayment.fromMap(Map<String, dynamic> map) => DebtPayment(
        id: map['id'] as int,
        amount: (map['amount'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
        walletId: map['walletId'] as int?,
      );
}

class DebtModel {
  final int id;
  final DebtType type;
  final String person;
  final double amount;
  final DateTime createdDate;
  final DateTime dueDate;
  final String note;

  /// Dompet yang menerima (utang) atau mengeluarkan (piutang) uang pokok.
  /// null = saldo dompet tidak berubah saat dicatat.
  final int? walletId;
  final List<DebtPayment> payments;

  const DebtModel({
    required this.id,
    required this.type,
    required this.person,
    required this.amount,
    required this.createdDate,
    required this.dueDate,
    this.note = '',
    this.walletId,
    this.payments = const [],
  });

  bool get isPayable => type == DebtType.payable;
  double get paidAmount => payments.fold(0.0, (sum, p) => sum + p.amount);
  double get remaining => amount - paidAmount;

  DebtStatus get status {
    if (remaining <= 0) return DebtStatus.paid;
    return paidAmount > 0 ? DebtStatus.partial : DebtStatus.unpaid;
  }

  bool isOverdue(DateTime today) =>
      status != DebtStatus.paid &&
      dueDate.isBefore(DateTime(today.year, today.month, today.day));

  DebtModel copyWith({
    String? person,
    double? amount,
    DateTime? dueDate,
    String? note,
    List<DebtPayment>? payments,
  }) =>
      DebtModel(
        id: id,
        type: type,
        person: person ?? this.person,
        amount: amount ?? this.amount,
        createdDate: createdDate,
        dueDate: dueDate ?? this.dueDate,
        note: note ?? this.note,
        walletId: walletId,
        payments: payments ?? this.payments,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type.name,
        'person': person,
        'amount': amount,
        'createdDate': createdDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'note': note,
        'walletId': walletId,
        'payments': payments.map((p) => p.toMap()).toList(),
      };

  factory DebtModel.fromMap(Map<String, dynamic> map) => DebtModel(
        id: map['id'] as int,
        type: DebtType.values.byName(map['type'] as String),
        person: map['person'] as String,
        amount: (map['amount'] as num).toDouble(),
        createdDate: DateTime.parse(map['createdDate'] as String),
        dueDate: DateTime.parse(map['dueDate'] as String),
        note: map['note'] as String? ?? '',
        walletId: map['walletId'] as int?,
        payments: (map['payments'] as List<dynamic>)
            .map((p) => DebtPayment.fromMap(p as Map<String, dynamic>))
            .toList(),
      );
}
