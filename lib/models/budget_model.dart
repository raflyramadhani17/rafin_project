import '../core/utils/formatters.dart';

/// Anggaran bulanan. [category] kosong (null) berarti batas untuk
/// SEMUA pengeluaran. Batas berlaku setiap bulan sampai diubah/dihapus.
class BudgetModel {
  final int id;
  final String? category;
  final double limit;

  const BudgetModel({required this.id, this.category, required this.limit});

  bool get isOverall => category == null;
  String get label => category ?? 'Semua Pengeluaran';

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category,
        'limit': limit,
      };

  factory BudgetModel.fromMap(Map<String, dynamic> map) => BudgetModel(
        id: map['id'] as int,
        category: map['category'] as String?,
        limit: (map['limit'] as num).toDouble(),
      );
}

/// safe: di bawah 80%, warning: 80% sampai kurang dari 100%, exceeded: 100% ke atas.
enum BudgetLevel { safe, warning, exceeded }

/// Pemakaian satu anggaran pada satu bulan.
class BudgetStatus {
  final BudgetModel budget;
  final double spent;

  const BudgetStatus(this.budget, this.spent);

  double get limit => budget.limit;

  /// Selisih; negatif jika melebihi batas.
  double get remaining => limit - spent;

  /// Untuk progress bar (0.0 sampai 1.0).
  double get progress =>
      limit <= 0 ? 0.0 : (spent / limit).clamp(0.0, 1.0).toDouble();

  /// Persen pemakaian (dibulatkan ke bawah, bisa lebih dari 100).
  int get percent => limit <= 0 ? 0 : (spent * 100 / limit).floor();

  BudgetLevel get level {
    if (limit <= 0) return BudgetLevel.safe;
    if (spent >= limit) return BudgetLevel.exceeded;
    // spent/limit >= 0.8, ditulis dengan perkalian agar tidak kena pembulatan.
    if (spent * 10 >= limit * 8) return BudgetLevel.warning;
    return BudgetLevel.safe;
  }

  String get title =>
      budget.isOverall ? 'Anggaran bulanan' : 'Anggaran ${budget.category}';

  /// Kalimat status, mis. "sudah 85% terpakai".
  String get statement {
    switch (level) {
      case BudgetLevel.exceeded:
        return spent > limit
            ? 'melebihi batas sebesar ${Formatters.rupiah(spent - limit)}'
            : 'sudah habis (100%)';
      case BudgetLevel.warning:
        return 'sudah $percent% terpakai';
      case BudgetLevel.safe:
        return 'masih aman ($percent% terpakai)';
    }
  }
}

/// Peringatan yang muncul setelah sebuah transaksi dicatat/diubah.
class BudgetAlert {
  final BudgetModel budget;
  final BudgetLevel level;
  final String text;

  const BudgetAlert({
    required this.budget,
    required this.level,
    required this.text,
  });
}

/// Ringkasan untuk kartu di Beranda.
/// Jika ada anggaran "semua pengeluaran", itu yang dipakai; jika tidak,
/// jumlah semua anggaran kategori.
class BudgetSummary {
  final double limit;
  final double spent;

  /// Jumlah anggaran yang sudah 80% ke atas.
  final int attention;

  const BudgetSummary({
    required this.limit,
    required this.spent,
    required this.attention,
  });

  bool get hasBudget => limit > 0;
}
