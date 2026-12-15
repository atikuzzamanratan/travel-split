import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('creates a trip, people, and an equal-split expense', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final harness = await pumpTravelSplitApp(tester);
    addTearDown(harness.dispose);

    await tester.tap(find.widgetWithText(FilledButton, 'New trip').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Trip name'),
      'Beach Weekend',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Beach Weekend'), findsWidgets);
    expect(find.text('Overview'), findsWidgets);

    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_add_alt_1));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Alice');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Alice'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_add_alt_1));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Bob');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('Bob'), findsOneWidget);

    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.receipt_long));
    await tester.pumpAndSettle();

    expect(find.text('New expense'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'What for?'),
      'Dinner',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount (BDT)'),
      '100.00',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Dinner'), findsOneWidget);
    expect(find.textContaining('100.00'), findsWidgets);
  });

  testWidgets('overview balances and recording a settlement', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final harness = await pumpTravelSplitApp(tester);
    addTearDown(harness.dispose);

    await tester.tap(find.widgetWithText(FilledButton, 'New trip').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Trip name'),
      'City Break',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_add_alt_1));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Alice');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_add_alt_1));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Bob');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.receipt_long));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'What for?'),
      'Taxi',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount (BDT)'),
      '100.00',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(find.text('Total expenses'), findsOneWidget);
    expect(find.textContaining('100.00'), findsWidgets);
    expect(find.textContaining('Should receive'), findsWidgets);
    expect(find.textContaining('Owes'), findsWidgets);

    await tester.tap(find.text('Settle'));
    await tester.pumpAndSettle();
    expect(find.text('Suggested payments'), findsOneWidget);
    expect(find.text('Mark recorded'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Mark recorded'));
    await tester.pumpAndSettle();
    expect(find.text('From (who pays)'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('From (who pays)'), findsNothing);
    expect(find.text('Everyone is settled. Nice!'), findsOneWidget);
    expect(find.textContaining('→'), findsWidgets);

    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    expect(find.text('Settled up'), findsWidgets);
  });
}
