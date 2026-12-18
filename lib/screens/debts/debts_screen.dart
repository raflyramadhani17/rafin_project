import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/debt_model.dart';
import '../../services/finance_scope.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';
import 'debt_detail_screen.dart';
import 'debt_form_screen.dart';

/// Daftar utang (saya berutang) dan piutang (orang berutang kepada saya).
class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  DebtType _type = DebtType.payable;

  @override
  Widget build(BuildContext context) {
    final store = FinanceScope.of(context);
    final items = store.debts.where((d) => d.type == _type).toList();
    final payable = _type == DebtType.payable;

    return Scaffold(
      appBar: AppBar(title: const Text('Utang & Piutang')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => openPage(context, DebtFormScreen(initialType: _type)),
        icon: const Icon(Icons.add_rounded),
        label: Text(_type.label),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          ChoiceRow<DebtType>(
            values: DebtType.values,
            selected: _type,
            labelOf: (t) => t.label,
            onSelected: (t) => setState(() => _type = t),
          ),
          const SizedBox(height: 12),
          Text(
            payable ? 'Total yang harus saya bayar' : 'Total yang akan saya terima',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          Text(
            Formatters.rupiah(store.outstanding(_type)),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: payable ? AppColors.expense : AppColors.emeraldDark,
            ),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            EmptyState(
              icon: Icons.handshake_rounded,
              message: 'Belum ada catatan ${_type.label.toLowerCase()}.',
            ),
          for (final d in items)
            RafinCard(
              onTap: () => openPage(context, DebtDetailScreen(debtId: d.id)),
              child: InfoRow(
                icon: d.status == DebtStatus.paid
                    ? Icons.check_circle_rounded
                    : Icons.handshake_rounded,
                title: d.person,
                subtitle:
                    '${payable ? 'Saya berutang' : 'Berutang ke saya'}\nJatuh tempo ${Formatters.fullDate(d.dueDate)}\n${d.status.label}${d.isOverdue(store.today) ? ' • Terlambat' : ''}',
                trailing: Formatters.rupiah(
                    d.status == DebtStatus.paid ? d.amount : d.remaining),
                color: d.isOverdue(store.today)
                    ? AppColors.expense
                    : AppColors.emeraldDark,
                softColor: d.isOverdue(store.today)
                    ? AppColors.expenseSoft
                    : AppColors.mint,
              ),
            ),
        ],
      ),
    );
  }
}
