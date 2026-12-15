import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';

import '../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows trips empty state in English by default', (tester) async {
    final harness = await pumpTravelSplitApp(tester);
    addTearDown(harness.dispose);

    expect(find.text('Trips'), findsWidgets);
    expect(find.text('No trips yet'), findsOneWidget);
    expect(find.text('New trip'), findsWidgets);
  });

  testWidgets('settings can switch language to Bangla', (tester) async {
    final harness = await pumpTravelSplitApp(tester);
    addTearDown(harness.dispose);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bangla'));
    await tester.pumpAndSettle();

    // Banglish BN keeps "Settings" as a common English word.
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('বাংলা'), findsOneWidget);
  });

  testWidgets('settings can select dark theme', (tester) async {
    final harness = await pumpTravelSplitApp(tester);
    addTearDown(harness.dispose);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    final scaffoldContext = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(scaffoldContext).brightness, Brightness.dark);
  });

  testWidgets('settings opens about and privacy screens', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final harness = await pumpTravelSplitApp(tester);
    addTearDown(harness.dispose);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Default currency'), findsOneWidget);

    await tester.ensureVisible(find.text('About'));
    await tester.tap(find.text('About').last);
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsWidgets);
    expect(find.textContaining('No account'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Privacy'));
    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('private storage'), findsOneWidget);
    expect(find.textContaining('AdMob'), findsOneWidget);
  });

  testWidgets('AppLocalizations supports en and bn', (tester) async {
    expect(AppLocalizations.supportedLocales, contains(const Locale('en')));
    expect(AppLocalizations.supportedLocales, contains(const Locale('bn')));
  });
}
