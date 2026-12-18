import 'package:flutter/material.dart';

const List<String> incomeCategories = ['Gaji', 'Freelance', 'Lainnya'];

const List<String> expenseCategories = [
  'Makanan', 'Transportasi', 'Belanja', 'Hiburan', 'Tagihan', 'Cicilan', 'Lainnya',
];

/// Memilih ikon berdasarkan nama kategori transaksi.
IconData categoryIcon(String category) {
  switch (category) {
    case 'Gaji':
      return Icons.account_balance_wallet_rounded;
    case 'Freelance':
      return Icons.laptop_mac_rounded;
    case 'Makanan':
      return Icons.restaurant_rounded;
    case 'Transportasi':
      return Icons.directions_bus_rounded;
    case 'Belanja':
      return Icons.shopping_bag_rounded;
    case 'Hiburan':
      return Icons.movie_rounded;
    case 'Tagihan':
      return Icons.receipt_long_rounded;
    case 'Cicilan':
      return Icons.credit_card_rounded;
    case 'Utang':
    case 'Piutang':
      return Icons.handshake_rounded;
    default:
      return Icons.category_rounded;
  }
}

/// Warna tetap per kategori, dipakai di grafik pengeluaran.
Color categoryColor(String category) {
  switch (category) {
    case 'Makanan':
      return const Color(0xFFF97316);
    case 'Transportasi':
      return const Color(0xFF3B82F6);
    case 'Belanja':
      return const Color(0xFFEC4899);
    case 'Hiburan':
      return const Color(0xFF8B5CF6);
    case 'Tagihan':
      return const Color(0xFF14B8A6);
    case 'Cicilan':
      return const Color(0xFFEAB308);
    case 'Lainnya':
      return const Color(0xFF94A3B8);
    default:
      return const Color(0xFF64748B);
  }
}
