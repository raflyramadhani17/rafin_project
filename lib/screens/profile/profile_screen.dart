import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/rafin_logo.dart';
import '../budget/budget_screen.dart';
import '../calendar/calendar_screen.dart';
import '../debts/debts_screen.dart';
import '../recurring/recurring_screen.dart';
import '../wallets/wallets_screen.dart';
import 'profile_form_screen.dart';

const String appVersion = '0.1.0';

/// Tab Profil: kartu akun, ringkasan, pintasan, dan pengaturan data.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _reset(BuildContext context) async {
    final store = FinanceScope.read(context);
    final yes = await confirmAction(
      context,
      title: 'Hapus semua data keuangan?',
      message:
          'SEMUA dompet, transaksi, transfer, utang, jadwal, dan anggaran akan dihapus permanen. Profil tetap disimpan.',
      confirmLabel: 'Hapus semua',
    );
    if (!yes || !context.mounted) return;
    store.resetToEmpty();
    showMessage(context, 'Data keuangan dikosongkan.');
  }

  void _about(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'RAFIN',
      applicationVersion: 'Versi $appVersion',
      applicationIcon: const RafinLogo(size: 48),
      applicationLegalese: 'Rafly Finance - aplikasi pengelolaan keuangan pribadi.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final profile = store.profile;
    final today = store.today;
    final monthIncome = store.transactions
        .where((t) =>
            t.isIncome &&
            t.date.year == today.year &&
            t.date.month == today.month)
        .fold(0.0, (sum, t) => sum + t.amount);
    final monthNet = monthIncome - store.monthExpense;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          const Text(
            'Profil',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),

          // Kartu akun
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                      child: ProfileAvatar(profile: profile, radius: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            profile.email.isEmpty
                                ? 'Email belum diisi'
                                : profile.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.white.withAlpha(200),
                              fontSize: 13,
                            ),
                          ),
                          if (profile.phone.isNotEmpty)
                            Text(
                              profile.phone,
                              style: TextStyle(
                                color: AppColors.white.withAlpha(200),
                                fontSize: 13,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton.filled(
                      tooltip: 'Edit profil',
                      onPressed: () =>
                          openPage(context, const ProfileFormScreen()),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.white.withAlpha(40),
                        foregroundColor: AppColors.white,
                      ),
                      icon: const Icon(Icons.edit_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.white.withAlpha(30),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified_user_rounded,
                          color: AppColors.mint, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Memakai RAFIN sejak ${Formatters.monthYear(profile.joinedAt)}',
                          style: const TextStyle(
                              color: AppColors.white, fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Ringkasan
          Row(
            children: [
              _StatTile(
                label: 'Transaksi',
                value: '${store.transactions.length}',
                icon: Icons.receipt_long_rounded,
              ),
              const SizedBox(width: 10),
              _StatTile(
                label: 'Dompet',
                value: '${store.wallets.length}',
                icon: Icons.account_balance_wallet_rounded,
              ),
              const SizedBox(width: 10),
              _StatTile(
                label: 'Bersih bln ini',
                value:
                    '${monthNet < 0 ? '-' : ''}${Formatters.compact(monthNet)}',
                icon: monthNet < 0
                    ? Icons.trending_down_rounded
                    : Icons.trending_up_rounded,
                color: monthNet < 0 ? AppColors.expense : AppColors.emeraldDark,
              ),
            ],
          ),

          const _GroupTitle('Keuangan Saya'),
          _MenuGroup(children: [
            _MenuItem(
              icon: Icons.account_balance_wallet_rounded,
              title: 'Dompet',
              subtitle:
                  '${store.wallets.length} dompet - ${Formatters.rupiah(store.totalBalance)}',
              onTap: () => openPage(context, const WalletsScreen()),
            ),
            _MenuItem(
              icon: Icons.savings_rounded,
              title: 'Anggaran Bulanan',
              subtitle: '${store.budgets.length} anggaran aktif',
              onTap: () => openPage(context, const BudgetScreen()),
            ),
            _MenuItem(
              icon: Icons.event_repeat_rounded,
              title: 'Transaksi Berulang',
              subtitle: '${store.recurring.length} jadwal',
              onTap: () => openPage(context, const RecurringScreen()),
            ),
            _MenuItem(
              icon: Icons.handshake_rounded,
              title: 'Utang & Piutang',
              subtitle: '${store.debts.length} catatan',
              onTap: () => openPage(context, const DebtsScreen()),
            ),
            _MenuItem(
              icon: Icons.calendar_month_rounded,
              title: 'Kalender Keuangan',
              onTap: () => openPage(context, const CalendarScreen()),
            ),
          ]),

          const _GroupTitle('Akun'),
          _MenuGroup(children: [
            _MenuItem(
              icon: Icons.person_rounded,
              title: 'Edit Profil',
              subtitle: 'Nama, email, nomor HP, warna avatar',
              onTap: () => openPage(context, const ProfileFormScreen()),
            ),
            const _MenuItem(
              icon: Icons.phone_iphone_rounded,
              title: 'Penyimpanan Data',
              subtitle: 'Tersimpan di perangkat ini (offline)',
            ),
          ]),

          const _GroupTitle('Lainnya'),
          _MenuGroup(children: [
            _MenuItem(
              icon: Icons.info_outline_rounded,
              title: 'Tentang RAFIN',
              subtitle: 'Versi $appVersion',
              onTap: () => _about(context),
            ),
            _MenuItem(
              icon: Icons.delete_forever_rounded,
              title: 'Hapus Semua Data Keuangan',
              subtitle: 'Mulai dari kosong',
              color: AppColors.expense,
              softColor: AppColors.expenseSoft,
              onTap: () => _reset(context),
            ),
          ]),
          const SizedBox(height: 24),
          const Center(
            child: Text(
              'RAFIN - Rafly Finance',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.color = AppColors.emeraldDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  final String text;
  const _GroupTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  final List<Widget> children;
  const _MenuGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 64, color: AppColors.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color color;
  final Color softColor;

  const _MenuItem({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.color = AppColors.emeraldDark,
    this.softColor = AppColors.mint,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: softColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: color == AppColors.expense ? color : AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
      trailing: onTap == null
          ? null
          : const Icon(Icons.chevron_right_rounded,
              color: AppColors.textSecondary),
    );
  }
}
