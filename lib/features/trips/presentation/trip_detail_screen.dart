import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/core/currency/format_money_ref.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/core/widgets/list_query_bar.dart';
import 'package:travelsplit/core/widgets/multi_line_list_subtitle.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/expenses/domain/expense_kind.dart';
import 'package:travelsplit/features/balances/presentation/overview_tab.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/expenses/presentation/category_labels.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/export/presentation/trip_export_sheet.dart';
import 'package:travelsplit/features/funds/presentation/funds_providers.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/participants/presentation/participant_editor.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/presentation/settle_tab.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/presentation/trip_cover_image.dart';
import 'package:travelsplit/features/trips/presentation/trip_info_details.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class TripDetailScreen extends ConsumerStatefulWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  ConsumerState<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends ConsumerState<TripDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _invalidateBalances() {
    final tripId = widget.tripId;
    ref.invalidate(tripBalanceSummaryProvider(tripId));
    ref.invalidate(settlementSuggestionsProvider(tripId));
    ref.invalidate(settlementsByTripProvider(tripId));
    ref.invalidate(multiCurrencyBalanceSummaryProvider(tripId));
    ref.invalidate(tripCurrenciesProvider(tripId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tripId = widget.tripId;
    final tripAsync = ref.watch(tripProvider(tripId));
    final participantsAsync = ref.watch(participantsByTripProvider(tripId));
    final expensesAsync = ref.watch(expensesByTripProvider(tripId));
    final categoriesAsync = ref.watch(expenseCategoriesProvider);

    return tripAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.tripDetailTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.tripDetailTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(failureMessage(error), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(tripProvider(tripId)),
                  child: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (trip) {
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.tripDetailTitle)),
            body: Center(child: Text(l10n.tripNotFound)),
          );
        }

        final tabIndex = _tabs.index;
        final showFab =
            tabIndex != 0 || (tabIndex == 0 && trip.usesCommonFund);

        return Scaffold(
          appBar: AppBar(
            title: Text(trip.name),
            actions: [
              IconButton(
                tooltip: l10n.commonShare,
                onPressed: () =>
                    showTripExportSheet(context: context, ref: ref, trip: trip),
                icon: const Icon(Icons.share_outlined),
              ),
              IconButton(
                tooltip: l10n.tripSettingsTitle,
                onPressed: () => context.push(AppRoutes.tripSettings(trip.id)),
                icon: const Icon(Icons.settings_outlined),
              ),
              IconButton(
                tooltip: l10n.tripEditTitle,
                onPressed: () => context.push(AppRoutes.tripEdit(trip.id)),
                icon: const Icon(Icons.edit_outlined),
              ),
              PopupMenuButton<_TripAction>(
                onSelected: (action) => _onTripAction(trip, action),
                itemBuilder: (context) => [
                  if (trip.status == TripStatus.active)
                    PopupMenuItem(
                      value: _TripAction.archive,
                      child: Text(l10n.tripArchiveAction),
                    )
                  else
                    PopupMenuItem(
                      value: _TripAction.restore,
                      child: Text(l10n.tripRestoreAction),
                    ),
                ],
              ),
            ],
            bottom: TabBar(
              controller: _tabs,
              isScrollable: true,
              tabs: [
                Tab(text: l10n.tripTabOverview),
                Tab(text: l10n.tripTabExpenses),
                Tab(text: l10n.tripTabPeople),
                Tab(text: l10n.tripTabSettle),
              ],
            ),
          ),
          floatingActionButton: showFab
              ? FloatingActionButton.extended(
                  onPressed: () async {
                    if (tabIndex == 0 && trip.usesCommonFund) {
                      await context.push(AppRoutes.fundDepositNew(tripId));
                      ref.invalidate(fundDepositsByTripProvider(tripId));
                      _invalidateBalances();
                    } else if (tabIndex == 1) {
                      await context.push(AppRoutes.expenseNew(tripId));
                      ref.invalidate(expensesByTripProvider(tripId));
                      _invalidateBalances();
                    } else if (tabIndex == 2) {
                      final participants =
                          participantsAsync.asData?.value ?? [];
                      await showParticipantEditor(
                        context: context,
                        ref: ref,
                        tripId: tripId,
                        currentParticipants: participants,
                      );
                      _invalidateBalances();
                    } else if (tabIndex == 3) {
                      await context.push(
                        AppRoutes.settlementNew(
                          tripId,
                          currencyCode: trip.currencyCode,
                        ),
                      );
                      _invalidateBalances();
                    }
                  },
                  icon: Icon(switch (tabIndex) {
                    0 => Icons.savings_outlined,
                    1 => Icons.receipt_long,
                    2 => Icons.person_add_alt_1,
                    _ => Icons.handshake_outlined,
                  }),
                  label: Text(switch (tabIndex) {
                    0 => l10n.fundDepositAddCta,
                    1 => l10n.expenseAddCta,
                    2 => l10n.participantAddCta,
                    _ => l10n.settleAddCta,
                  }),
                )
              : null,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TripDetailHeader(trip: trip),
              const Divider(height: 1),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    OverviewTab(trip: trip),
                    _ExpensesTab(
                      trip: trip,
                      expensesAsync: expensesAsync,
                      participants: participantsAsync.asData?.value ?? [],
                      categories: categoriesAsync.asData?.value ?? [],
                      onRetry: () =>
                          ref.invalidate(expensesByTripProvider(tripId)),
                      onEdit: (expense) async {
                        await context.push(
                          AppRoutes.expenseEdit(tripId, expense.id),
                        );
                        ref.invalidate(expensesByTripProvider(tripId));
                        _invalidateBalances();
                      },
                      onDelete: _deleteExpense,
                    ),
                    _PeopleTab(
                      tripId: tripId,
                      participantsAsync: participantsAsync,
                      onRetry: () =>
                          ref.invalidate(participantsByTripProvider(tripId)),
                      onAction: _onParticipantAction,
                    ),
                    SettleTab(trip: trip),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _onTripAction(Trip trip, _TripAction action) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(tripRepositoryProvider);

    switch (action) {
      case _TripAction.archive:
        final result = await repo.archive(trip.id);
        if (!mounted) return;
        result.fold(
          onSuccess: (_) {
            refreshTripLists(ref);
            ref.invalidate(tripProvider(trip.id));
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.tripArchivedMessage)));
            context.pop();
          },
          onFailure: (failure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
          },
        );
      case _TripAction.restore:
        final result = await repo.restore(trip.id);
        if (!mounted) return;
        result.fold(
          onSuccess: (_) {
            refreshTripLists(ref);
            ref.invalidate(tripProvider(trip.id));
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.tripRestoredMessage)));
          },
          onFailure: (failure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
          },
        );
    }
  }

  Future<void> _onParticipantAction(
    Participant participant,
    List<Participant> all,
    _ParticipantAction action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final tripId = widget.tripId;
    switch (action) {
      case _ParticipantAction.edit:
        await showParticipantEditor(
          context: context,
          ref: ref,
          tripId: tripId,
          existing: participant,
          currentParticipants: all,
        );
        _invalidateBalances();
      case _ParticipantAction.leave:
        var leaveDate = participant.leftOn ?? DateOnly.today();
        final confirmed = await showDialog<DateOnly>(
          context: context,
          builder: (context) {
            return StatefulBuilder(
              builder: (context, setLocal) {
                return AlertDialog(
                  title: Text(l10n.participantLeaveTitle),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.participantLeaveBody),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.participantLeaveDateLabel),
                        subtitle: Text(DateDisplay.format(leaveDate)),
                        trailing: IconButton(
                          icon: const Icon(Icons.calendar_today_outlined),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime(
                                leaveDate.year,
                                leaveDate.month,
                                leaveDate.day,
                              ),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              setLocal(
                                () => leaveDate = DateOnly.fromDateTime(picked),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.commonCancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, leaveDate),
                      child: Text(l10n.participantLeaveAction),
                    ),
                  ],
                );
              },
            );
          },
        );
        if (confirmed == null || !mounted) return;
        final leaveResult = await ref
            .read(participantRepositoryProvider)
            .update(participant.copyWith(leftOn: confirmed));
        if (!mounted) return;
        leaveResult.fold(
          onSuccess: (_) {
            ref.invalidate(participantsByTripProvider(tripId));
            _invalidateBalances();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.participantLeftMessage)),
            );
          },
          onFailure: (failure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
          },
        );
      case _ParticipantAction.rejoin:
        final rejoinResult = await ref
            .read(participantRepositoryProvider)
            .update(participant.copyWith(clearLeftOn: true));
        if (!mounted) return;
        rejoinResult.fold(
          onSuccess: (_) {
            ref.invalidate(participantsByTripProvider(tripId));
            _invalidateBalances();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.participantRejoinedMessage)),
            );
          },
          onFailure: (failure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
          },
        );
      case _ParticipantAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.participantDeleteTitle),
            content: Text(l10n.participantDeleteBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.commonDelete),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
        final result = await ref
            .read(participantRepositoryProvider)
            .delete(participant.id);
        if (!mounted) return;
        result.fold(
          onSuccess: (_) {
            ref.invalidate(participantsByTripProvider(tripId));
            _invalidateBalances();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.participantDeletedMessage)),
            );
          },
          onFailure: (failure) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
          },
        );
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.expenseDeleteTitle),
        content: Text(l10n.expenseDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final result = await ref.read(expenseRepositoryProvider).delete(expense.id);
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        ref.invalidate(expensesByTripProvider(widget.tripId));
        _invalidateBalances();
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.expenseDeletedMessage)));
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
      },
    );
  }
}

class _PeopleTab extends StatefulWidget {
  const _PeopleTab({
    required this.tripId,
    required this.participantsAsync,
    required this.onRetry,
    required this.onAction,
  });

  final String tripId;
  final AsyncValue<List<Participant>> participantsAsync;
  final VoidCallback onRetry;
  final void Function(
    Participant participant,
    List<Participant> all,
    _ParticipantAction action,
  )
  onAction;

  @override
  State<_PeopleTab> createState() => _PeopleTabState();
}

class _PeopleTabState extends State<_PeopleTab> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return widget.participantsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(failureMessage(error)),
            FilledButton(
              onPressed: widget.onRetry,
              child: Text(l10n.commonRetry),
            ),
          ],
        ),
      ),
      data: (participants) {
        if (participants.isEmpty) {
          return Center(child: Text(l10n.participantsEmpty));
        }

        final sorted = [...participants]..sort(
            (a, b) => a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            ),
          );

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: sorted.length,
          itemBuilder: (context, index) {
            final participant = sorted[index];
            return Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              child: ListTile(
                leading: NumberedListBadge(number: index + 1),
                title: Text(participant.displayName),
                subtitle: MultiLineListSubtitle(
                  lines: [
                    if (participant.hasLeft)
                      l10n.participantLeftUntil(
                        DateDisplay.format(participant.leftOn!),
                      ),
                    if (participant.note != null &&
                        participant.note!.trim().isNotEmpty)
                      participant.note!,
                  ],
                ),
                trailing: PopupMenuButton<_ParticipantAction>(
                  onSelected: (action) => widget.onAction(
                    participant,
                    participants,
                    action,
                  ),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _ParticipantAction.edit,
                      child: Text(l10n.commonEdit),
                    ),
                    if (participant.hasLeft)
                      PopupMenuItem(
                        value: _ParticipantAction.rejoin,
                        child: Text(l10n.participantRejoinAction),
                      )
                    else
                      PopupMenuItem(
                        value: _ParticipantAction.leave,
                        child: Text(l10n.participantLeaveAction),
                      ),
                    PopupMenuItem(
                      value: _ParticipantAction.delete,
                      child: Text(l10n.commonDelete),
                    ),
                  ],
                ),
                onTap: () => context.push(
                  AppRoutes.participantDetail(
                    widget.tripId,
                    participant.id,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

enum _ExpenseSort { dateNewest, dateOldest, amountHigh, amountLow, nameAsc }

class _ExpensesTab extends ConsumerStatefulWidget {
  const _ExpensesTab({
    required this.trip,
    required this.expensesAsync,
    required this.participants,
    required this.categories,
    required this.onRetry,
    required this.onEdit,
    required this.onDelete,
  });

  final Trip trip;
  final AsyncValue<List<Expense>> expensesAsync;
  final List<Participant> participants;
  final List<ExpenseCategory> categories;
  final VoidCallback onRetry;
  final Future<void> Function(Expense expense) onEdit;
  final Future<void> Function(Expense expense) onDelete;

  @override
  ConsumerState<_ExpensesTab> createState() => _ExpensesTabState();
}

class _ExpensesTabState extends ConsumerState<_ExpensesTab> {
  var _sort = _ExpenseSort.dateNewest;
  var _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tripCurrencies =
        ref.watch(tripCurrenciesProvider(widget.trip.id)).asData?.value ?? [];

    return widget.expensesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(failureMessage(error)),
            FilledButton(
              onPressed: widget.onRetry,
              child: Text(l10n.commonRetry),
            ),
          ],
        ),
      ),
      data: (expenses) {
        if (expenses.isEmpty) {
          return Center(child: Text(l10n.expensesEmpty));
        }

        final categoryIds = {
          for (final e in expenses) e.categoryId,
        };
        final filterOptions = <ListQueryOption<String>>[
          ListQueryOption(value: 'all', label: l10n.listFilterAll),
          ListQueryOption(
            value: 'kind:${ExpenseKind.standard.name}',
            label: l10n.expenseKindStandard,
          ),
          ListQueryOption(
            value: 'kind:${ExpenseKind.advance.name}',
            label: l10n.expenseKindAdvance,
          ),
          for (final category in widget.categories)
            if (categoryIds.contains(category.id))
              ListQueryOption(
                value: 'category:${category.id}',
                label: categoryLabel(l10n, category.nameKey),
              ),
        ];

        final filtered = [
          for (final expense in expenses)
            if (_matchesExpenseFilter(expense)) expense,
        ];
        filtered.sort(_compareExpenses);

        return Column(
          children: [
            ListQueryBar<_ExpenseSort, String>(
              sortLabel: l10n.listSortLabel,
              sortValue: _sort,
              sortOptions: [
                ListQueryOption(
                  value: _ExpenseSort.dateNewest,
                  label: l10n.listSortDateNewest,
                ),
                ListQueryOption(
                  value: _ExpenseSort.dateOldest,
                  label: l10n.listSortDateOldest,
                ),
                ListQueryOption(
                  value: _ExpenseSort.amountHigh,
                  label: l10n.listSortAmountHigh,
                ),
                ListQueryOption(
                  value: _ExpenseSort.amountLow,
                  label: l10n.listSortAmountLow,
                ),
                ListQueryOption(
                  value: _ExpenseSort.nameAsc,
                  label: l10n.listSortNameAsc,
                ),
              ],
              onSortChanged: (value) => setState(() => _sort = value),
              filterLabel: l10n.listFilterLabel,
              filterValue: _filter,
              filterOptions: filterOptions,
              onFilterChanged: (value) => setState(() => _filter = value),
              resultCountText: l10n.listResultCount(
                '${filtered.length}',
                '${expenses.length}',
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(child: Text(l10n.listFilterNoMatch))
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final expense = filtered[index];
                        final payer = widget.participants
                            .where((p) => p.id == expense.payerParticipantId)
                            .map((p) => p.displayName)
                            .firstOrNull;
                        final categoryName = widget.categories
                            .where((c) => c.id == expense.categoryId)
                            .map((c) => categoryLabel(l10n, c.nameKey))
                            .firstOrNull;
                        final minor = minorUnitForTripCurrency(
                          currencyCode: expense.currencyCode,
                          tripCurrencies: tripCurrencies,
                          fallbackMinorUnit: widget.trip.currencyMinorUnit,
                        );
                        final amount = formatMoneyWithRef(
                          ref,
                          minorUnits: expense.amountMinor,
                          currencyCode: expense.currencyCode,
                          minorUnit: minor,
                          symbolOverride: symbolForTripCurrency(
                            currencyCode: expense.currencyCode,
                            tripCurrencies: tripCurrencies,
                          ),
                        );

                        return ListTile(
                          isThreeLine: true,
                          leading: NumberedListBadge(number: index + 1),
                          title: Row(
                            children: [
                              Expanded(child: Text(expense.title)),
                              if (expense.isAdvance) ...[
                                const SizedBox(width: 8),
                                Chip(
                                  label: Text(l10n.expenseKindAdvanceBadge),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ],
                          ),
                          subtitle: MultiLineListSubtitle(
                            lines: [
                              ?categoryName,
                              DateDisplay.formatWithTime(
                                expense.expenseDate,
                                expense.expenseTimeMinutes,
                              ),
                              if (expense.paidFromFund)
                                l10n.expensePaidFromFund
                              else if (payer != null)
                                l10n.expenseListPaidBy(payer),
                              if (expense.note != null &&
                                  expense.note!.trim().isNotEmpty)
                                expense.note!.trim(),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(amount),
                              PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    await widget.onEdit(expense);
                                  } else if (value == 'delete') {
                                    await widget.onDelete(expense);
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text(l10n.commonEdit),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text(l10n.commonDelete),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          onTap: () => widget.onEdit(expense),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  bool _matchesExpenseFilter(Expense expense) {
    if (_filter == 'all') return true;
    if (_filter.startsWith('kind:')) {
      return expense.kind.name == _filter.substring(5);
    }
    if (_filter.startsWith('category:')) {
      return expense.categoryId == _filter.substring(9);
    }
    return true;
  }

  int _compareExpenses(Expense a, Expense b) {
    return switch (_sort) {
      _ExpenseSort.dateNewest => _compareExpenseDateTime(b, a),
      _ExpenseSort.dateOldest => _compareExpenseDateTime(a, b),
      _ExpenseSort.amountHigh => b.amountMinor.compareTo(a.amountMinor),
      _ExpenseSort.amountLow => a.amountMinor.compareTo(b.amountMinor),
      _ExpenseSort.nameAsc =>
        a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    };
  }

  int _compareExpenseDateTime(Expense a, Expense b) {
    final byDate = a.expenseDate.compareTo(b.expenseDate);
    if (byDate != 0) return byDate;
    return a.expenseTimeMinutes.compareTo(b.expenseTimeMinutes);
  }
}

class _TripDetailHeader extends ConsumerWidget {
  const _TripDetailHeader({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tripCurrencies =
        ref.watch(tripCurrenciesProvider(trip.id)).asData?.value ?? [];
    final currencyMarks = <String>{
      if (tripCurrencies.isEmpty)
        SupportedCurrencies.displayMarkFor(trip.currencyCode),
      for (final currency in tripCurrencies) currency.displayMark,
    }.join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TripCoverImage(
            tripName: trip.name,
            coverImagePath: trip.coverImagePath,
            radius: 32,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TripInfoDetails(
                  trip: trip,
                  currencyMarks: currencyMarks,
                  dense: true,
                  variant: TripInfoVariant.detail,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.tripOverviewHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _TripAction { archive, restore }

enum _ParticipantAction { edit, leave, rejoin, delete }
