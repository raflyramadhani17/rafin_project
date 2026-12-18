import '../core/utils/date_helpers.dart';
import 'transaction_model.dart';

enum Frequency {
  daily('Harian'),
  weekly('Mingguan'),
  monthly('Bulanan'),
  yearly('Tahunan');

  final String label;
  const Frequency(this.label);
}

/// Jadwal transaksi otomatis (gaji, tagihan, cicilan, dll).
///
/// Tanggal kejadian ke-n selalu dihitung dari [anchorDate], sehingga jadwal
/// tanggal 31 tidak bergeser permanen setelah melewati bulan Februari.
class RecurringModel {
  final int id;
  final String title;
  final String category;
  final double amount;
  final TransactionType type;
  final int walletId;
  final Frequency frequency;
  final DateTime anchorDate;

  /// Urutan kejadian berikutnya, dihitung dari [anchorDate].
  final int nextIndex;

  /// Berapa kali transaksi sudah dibuat.
  final int doneCount;

  /// Batas jumlah kejadian (mis. cicilan 12x). null = tanpa batas.
  final int? totalCount;
  final bool active;

  const RecurringModel({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.walletId,
    required this.frequency,
    required this.anchorDate,
    this.nextIndex = 0,
    this.doneCount = 0,
    this.totalCount,
    this.active = true,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isFinished => totalCount != null && doneCount >= totalCount!;
  DateTime get nextDate => occurrence(nextIndex);

  DateTime occurrence(int index) {
    final a = anchorDate;
    switch (frequency) {
      case Frequency.daily:
        return DateTime(a.year, a.month, a.day + index);
      case Frequency.weekly:
        return DateTime(a.year, a.month, a.day + 7 * index);
      case Frequency.monthly:
        return addMonths(a, index);
      case Frequency.yearly:
        return addMonths(a, 12 * index);
    }
  }

  RecurringModel copyWith({int? nextIndex, int? doneCount, bool? active}) =>
      RecurringModel(
        id: id,
        title: title,
        category: category,
        amount: amount,
        type: type,
        walletId: walletId,
        frequency: frequency,
        anchorDate: anchorDate,
        nextIndex: nextIndex ?? this.nextIndex,
        doneCount: doneCount ?? this.doneCount,
        totalCount: totalCount,
        active: active ?? this.active,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'type': type.name,
        'walletId': walletId,
        'frequency': frequency.name,
        'anchorDate': anchorDate.toIso8601String(),
        'nextIndex': nextIndex,
        'doneCount': doneCount,
        'totalCount': totalCount,
        'active': active,
      };

  factory RecurringModel.fromMap(Map<String, dynamic> map) => RecurringModel(
        id: map['id'] as int,
        title: map['title'] as String,
        category: map['category'] as String,
        amount: (map['amount'] as num).toDouble(),
        type: TransactionType.values.byName(map['type'] as String),
        walletId: map['walletId'] as int,
        frequency: Frequency.values.byName(map['frequency'] as String),
        anchorDate: DateTime.parse(map['anchorDate'] as String),
        nextIndex: map['nextIndex'] as int,
        doneCount: map['doneCount'] as int,
        totalCount: map['totalCount'] as int?,
        active: map['active'] as bool,
      );
}
