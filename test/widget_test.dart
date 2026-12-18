import 'package:flutter_test/flutter_test.dart';
import 'package:rafin/main.dart';
import 'package:rafin/services/finance_storage.dart';
import 'package:rafin/services/finance_store.dart';

void main() {
  testWidgets('Splash RAFIN tampil lalu pindah ke Beranda', (tester) async {
    final store = FinanceStore(storage: MemoryStorage());
    await tester.pumpWidget(RafinApp(store: store));
    expect(find.text('RAFIN'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Total Saldo'), findsOneWidget);
    expect(find.text('Dompet'), findsOneWidget);
    expect(find.text('Kalender'), findsOneWidget);
  });

  testWidgets('Tab Statistik dan halaman Anggaran bisa dibuka', (tester) async {
    final store = FinanceStore(storage: MemoryStorage());
    await tester.pumpWidget(RafinApp(store: store));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Statistik'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Saldo Bersih'), findsOneWidget);
    expect(find.text('Bulan Ini vs Bulan Lalu'), findsOneWidget);
  });

  testWidgets('Tab Profil tampil dan bisa membuka Edit Profil', (tester) async {
    final store = FinanceStore(storage: MemoryStorage());
    await tester.pumpWidget(RafinApp(store: store));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Profil'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Keuangan Saya'), findsOneWidget);
    expect(find.text('Rafly'), findsWidgets);

    await tester.tap(find.byTooltip('Edit profil'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan Profil'), findsOneWidget);
  });
}
