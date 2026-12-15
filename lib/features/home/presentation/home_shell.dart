import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/features/ads/presentation/adaptive_banner_ad.dart';

/// Bottom navigation shell: Trips + Settings.
///
/// Banner sits above the nav bar on the Trips tab only (non-critical surface).
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onTrips = navigationShell.currentIndex == 0;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onTrips) const AdaptiveBannerAd(),
            NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: navigationShell.goBranch,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.luggage_outlined),
                  selectedIcon: const Icon(Icons.luggage),
                  label: l10n.navTrips,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: l10n.navSettings,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
