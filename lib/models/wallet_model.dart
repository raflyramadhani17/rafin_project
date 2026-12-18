enum WalletType {
  cash('Tunai'),
  bank('Rekening Bank'),
  ewallet('E-Wallet');

  final String label;
  const WalletType(this.label);
}

/// Satu dompet. Saldo saat ini dihitung dari saldo awal + semua mutasi.
class WalletModel {
  final int id;
  final String name;
  final WalletType type;
  final double initialBalance;

  const WalletModel({
    required this.id,
    required this.name,
    required this.type,
    required this.initialBalance,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type.name,
        'initialBalance': initialBalance,
      };

  factory WalletModel.fromMap(Map<String, dynamic> map) => WalletModel(
        id: map['id'] as int,
        name: map['name'] as String,
        type: WalletType.values.byName(map['type'] as String),
        initialBalance: (map['initialBalance'] as num).toDouble(),
      );
}
