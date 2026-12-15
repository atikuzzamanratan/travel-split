import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelsplit/app/app.dart';
import 'package:travelsplit/features/ads/presentation/ads_providers.dart';
import 'package:travelsplit/features/settings/presentation/settings_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );

  await initializeMobileAds(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const TravelSplitApp(),
    ),
  );
}
