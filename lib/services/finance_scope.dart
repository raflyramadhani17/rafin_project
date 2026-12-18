import 'package:flutter/widgets.dart';
import 'finance_store.dart';

/// Membagikan FinanceStore ke semua halaman tanpa paket tambahan.
class FinanceScope extends InheritedNotifier<FinanceStore> {
  const FinanceScope({
    super.key,
    required FinanceStore store,
    required super.child,
  }) : super(notifier: store);

  /// Dipakai di build(): halaman otomatis diperbarui saat data berubah.
  static FinanceStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FinanceScope>()!.notifier!;

  /// Dipakai di initState() atau saat tombol ditekan.
  static FinanceStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FinanceScope>()!.notifier!;
}
