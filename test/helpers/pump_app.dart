import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelsplit/app/app.dart';
import 'package:travelsplit/core/database/app_database.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/features/ads/presentation/ads_providers.dart';
import 'package:travelsplit/features/settings/presentation/settings_providers.dart';

final class TestAppHarness {
  TestAppHarness(this.db);

  final AppDatabase db;

  Future<void> dispose() => db.close();
}

Future<TestAppHarness> pumpTravelSplitApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forExecutor(NativeDatabase.memory());

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
        adsEnabledProvider.overrideWithValue(false),
      ],
      child: const TravelSplitApp(),
    ),
  );
  await tester.pumpAndSettle();
  return TestAppHarness(db);
}
