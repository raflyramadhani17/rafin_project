import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';
import 'services/finance_scope.dart';
import 'services/finance_store.dart';

void main() {
  runApp(const RafinApp());
}

class RafinApp extends StatefulWidget {
  /// Opsional, dipakai untuk tes.
  final FinanceStore? store;
  const RafinApp({super.key, this.store});

  @override
  State<RafinApp> createState() => _RafinAppState();
}

class _RafinAppState extends State<RafinApp> with WidgetsBindingObserver {
  late final FinanceStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? FinanceStore();
    _store.load();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Aplikasi dibuka lagi: jalankan jadwal berulang yang jatuh tempo.
    if (state == AppLifecycleState.resumed) _store.processRecurring();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FinanceScope(
      store: _store,
      child: MaterialApp(
        title: 'RAFIN',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const SplashScreen(),
      ),
    );
  }
}
