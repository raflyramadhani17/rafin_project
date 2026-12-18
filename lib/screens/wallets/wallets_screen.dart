import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/wallet_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../transactions/history_screen.dart';
import '../transfer/transfer_screen.dart';
import 'wallet_form_screen.dart';

IconData walletIcon(WalletType type) {
  switch (type) {
    case WalletType.cash:
      return Icons.payments_rounded;
    case WalletType.bank:
      return Icons.account_balance_rounded;
    case WalletType.ewallet:
      return Icons.phone_android_rounded;
  }
}

/// Daftar semua dompet beserta saldonya.
class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  Future<void> _reset(BuildContext context) async {
    final store = FinanceScope.read(context);
    final yes = await confirmAction(
      context,
      title: 'Mulai dari kosong?',
      message:
          'SEMUA dompet, transaksi, transfer, utang, jadwal, dan anggaran akan dihapus permanen.',
      confirmLabel: 'Hapus semua',
    );
    if (yes) store.resetToEmpty();
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dompet Saya'),
        actions: [
          IconButton(
            tooltip: 'Transfer',
            onPressed: () => openPage(context, const TransferScreen()),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
          PopupMenuButton<String>(
            onSelected: (_) => _reset(context),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'reset', child: Text('Mulai dari kosong')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => openPage(context, const WalletFormScreen()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Dompet'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          Text(
            'Total ${Formatters.rupiah(store.totalBalance)}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 14),
          for (final w in store.wallets)
            RafinCard(
              onTap: () => openPage(context, HistoryScreen(walletId: w.id)),
              child: Row(
                children: [
                  Expanded(
                    child: InfoRow(
                      icon: walletIcon(w.type),
                      title: w.name,
                      subtitle:
                          '${w.type.label}\n${Formatters.rupiah(store.balanceOf(w.id))}',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Ubah',
                    onPressed: () =>
                        openPage(context, WalletFormScreen(wallet: w)),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
