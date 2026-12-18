import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';
import '../statistics/statistics_screen.dart';
import '../transactions/history_screen.dart';
import '../transactions/transaction_form_screen.dart';

/// Kerangka utama: isi halaman + bottom navigation bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const List<Widget> _pages = [
    DashboardScreen(),
    HistoryScreen(),
    StatisticsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final count = FinanceScope.read(context).takeAutoCreatedCount();
      if (count > 0) {
        showMessage(context, '$count transaksi berulang dicatat otomatis.');
      }
    });
  }

  void _onAddTransaction() => openPage(context, const TransactionFormScreen());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButton: _index <= 1
          ? FloatingActionButton.extended(
              onPressed: _onAddTransaction,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Transaksi'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.darkGreen),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: AppColors.darkGreen),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded, color: AppColors.darkGreen),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.darkGreen),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
