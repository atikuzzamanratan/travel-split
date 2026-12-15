import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/features/expenses/presentation/expense_form_screen.dart';
import 'package:travelsplit/features/funds/presentation/fund_deposit_form_screen.dart';
import 'package:travelsplit/features/home/presentation/home_shell.dart';
import 'package:travelsplit/features/participants/presentation/participant_detail_screen.dart';
import 'package:travelsplit/features/settings/presentation/about_screen.dart';
import 'package:travelsplit/features/settings/presentation/privacy_screen.dart';
import 'package:travelsplit/features/settings/presentation/settings_screen.dart';
import 'package:travelsplit/features/settlements/presentation/settlement_form_screen.dart';
import 'package:travelsplit/features/trips/presentation/archived_trips_screen.dart';
import 'package:travelsplit/features/trips/presentation/trip_detail_screen.dart';
import 'package:travelsplit/features/trips/presentation/trip_form_screen.dart';
import 'package:travelsplit/features/trips/presentation/trip_settings_screen.dart';
import 'package:travelsplit/features/trips/presentation/trips_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.trips,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.trips,
                name: 'trips',
                builder: (context, state) => const TripsScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    name: 'trip-new',
                    builder: (context, state) => const TripFormScreen(),
                  ),
                  GoRoute(
                    path: 'archived',
                    parentNavigatorKey: _rootNavigatorKey,
                    name: 'trips-archived',
                    builder: (context, state) => const ArchivedTripsScreen(),
                  ),
                  GoRoute(
                    path: ':tripId',
                    parentNavigatorKey: _rootNavigatorKey,
                    name: 'trip-detail',
                    builder: (context, state) {
                      final tripId = state.pathParameters['tripId']!;
                      return TripDetailScreen(tripId: tripId);
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'trip-edit',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          return TripFormScreen(tripId: tripId);
                        },
                      ),
                      GoRoute(
                        path: 'settings',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'trip-settings',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          return TripSettingsScreen(tripId: tripId);
                        },
                      ),
                      GoRoute(
                        path: 'expenses/new',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'expense-new',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          return ExpenseFormScreen(tripId: tripId);
                        },
                      ),
                      GoRoute(
                        path: 'expenses/:expenseId/edit',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'expense-edit',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          final expenseId = state.pathParameters['expenseId']!;
                          return ExpenseFormScreen(
                            tripId: tripId,
                            expenseId: expenseId,
                          );
                        },
                      ),
                      GoRoute(
                        path: 'people/:participantId',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'participant-detail',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          final participantId =
                              state.pathParameters['participantId']!;
                          return ParticipantDetailScreen(
                            tripId: tripId,
                            participantId: participantId,
                          );
                        },
                      ),
                      GoRoute(
                        path: 'fund-deposits/new',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'fund-deposit-new',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          return FundDepositFormScreen(tripId: tripId);
                        },
                      ),
                      GoRoute(
                        path: 'fund-deposits/:depositId/edit',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'fund-deposit-edit',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          final depositId = state.pathParameters['depositId']!;
                          return FundDepositFormScreen(
                            tripId: tripId,
                            depositId: depositId,
                          );
                        },
                      ),
                      GoRoute(
                        path: 'settlements/new',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'settlement-new',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          final q = state.uri.queryParameters;
                          return SettlementFormScreen(
                            tripId: tripId,
                            prefillFromId: q['fromId'],
                            prefillToId: q['toId'],
                            prefillAmountMinor: int.tryParse(
                              q['amountMinor'] ?? '',
                            ),
                            prefillCurrencyCode: q['currencyCode'],
                          );
                        },
                      ),
                      GoRoute(
                        path: 'settlements/:settlementId/edit',
                        parentNavigatorKey: _rootNavigatorKey,
                        name: 'settlement-edit',
                        builder: (context, state) {
                          final tripId = state.pathParameters['tripId']!;
                          final settlementId =
                              state.pathParameters['settlementId']!;
                          return SettlementFormScreen(
                            tripId: tripId,
                            settlementId: settlementId,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: 'settings',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'about',
                    parentNavigatorKey: _rootNavigatorKey,
                    name: 'about',
                    builder: (context, state) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'privacy',
                    parentNavigatorKey: _rootNavigatorKey,
                    name: 'privacy',
                    builder: (context, state) => const PrivacyScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
