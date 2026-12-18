import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';

/// DATA CONTOH untuk pemakaian pertama. Setelah itu data dibaca dari penyimpanan.
/// Bisa dihapus lewat halaman Dompet > "Mulai dari kosong".
class DummyData {
  DummyData._();

  static const double monthlyBudget = 3000000;

  /// Anggaran contoh: total bulanan + dua kategori.
  static List<BudgetModel> get budgets => const [
        BudgetModel(id: 30, limit: monthlyBudget),
        BudgetModel(id: 31, category: 'Makanan', limit: 500000),
        BudgetModel(id: 32, category: 'Hiburan', limit: 150000),
      ];

  static const int _tunai = 1;
  static const int _bank = 2;
  static const int _ewallet = 3;

  static List<WalletModel> get wallets => const [
        WalletModel(id: _tunai, name: 'Tunai', type: WalletType.cash, initialBalance: 0),
        WalletModel(id: _bank, name: 'Rekening Bank', type: WalletType.bank, initialBalance: 0),
        WalletModel(id: _ewallet, name: 'E-Wallet', type: WalletType.ewallet, initialBalance: 0),
      ];

  static DateTime _daysAgo(int d) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - d);
  }

  static List<TransactionModel> get transactions => [
        TransactionModel(id: 4, title: 'Gaji Bulanan', category: 'Gaji', amount: 5000000, type: TransactionType.income, date: _daysAgo(5), walletId: _bank),
        TransactionModel(id: 5, title: 'Proyek Desain', category: 'Freelance', amount: 750000, type: TransactionType.income, date: _daysAgo(3), walletId: _ewallet),
        TransactionModel(id: 6, title: 'Bayar Kos', category: 'Tagihan', amount: 1200000, type: TransactionType.expense, date: _daysAgo(4), walletId: _bank),
        TransactionModel(id: 7, title: 'Belanja Bulanan', category: 'Belanja', amount: 320000, type: TransactionType.expense, date: _daysAgo(1), walletId: _bank),
        TransactionModel(id: 8, title: 'Nonton Bioskop', category: 'Hiburan', amount: 120000, type: TransactionType.expense, date: _daysAgo(2), walletId: _ewallet),
        TransactionModel(id: 9, title: 'Makan Siang', category: 'Makanan', amount: 45000, type: TransactionType.expense, date: _daysAgo(0), walletId: _ewallet),
        TransactionModel(id: 10, title: 'Ongkos Bus', category: 'Transportasi', amount: 25000, type: TransactionType.expense, date: _daysAgo(0), walletId: _ewallet),
        TransactionModel(id: 11, title: 'Listrik & Internet', category: 'Tagihan', amount: 450000, type: TransactionType.expense, date: _daysAgo(6), walletId: _bank),
      ];
}
