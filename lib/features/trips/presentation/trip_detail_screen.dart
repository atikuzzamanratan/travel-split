import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/app/router/app_routes.dart';
import 'package:travelsplit/core/currency/format_money_ref.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/core/widgets/multi_line_list_subtitle.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/balances/presentation/overview_tab.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/expenses/presentation/category_labels.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/export/presentation/trip_export_sheet.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/participants/presentation/participant_editor.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/presentation/settle_tab.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/presentation/trip_cover_image.dart';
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
        final showFab = tabIndex != 0;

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
                  PopupMenuItem(
                    value: _TripAction.delete,
                    child: Text(l10n.tripDeleteAction),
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
                    if (tabIndex == 1) {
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
                    1 => Icons.receipt_long,
                    2 => Icons.person_add_alt_1,
                    _ => Icons.handshake_outlined,
                  }),
                  label: Text(switch (tabIndex) {
                    1 => l10n.expenseAddCta,
                    2 => l10n.participantAddCta,
                    _ => l10n.settleAddCta,
                  }),
                )
              : null,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                          if (trip.destination != null &&
                              trip.destination!.trim().isNotEmpty)
                            Text(
                              trip.destination!,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          Text(
                            [
                              SupportedCurrencies.displayMarkFor(
                                trip.currencyCode,
                              ),
                              if (trip.startDate != null ||
                                  trip.endDate != null)
                                '${trip.startDate?.toIso() ?? '…'} – ${trip.endDate?.toIso() ?? '…'}',
                              if (trip.status == TripStatus.archived)
                                l10n.tripStatusArchived,
                            ].join(' · '),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.tripOverviewHint,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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
      case _TripAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.tripDeleteTitle),
            content: Text(l10n.tripDeleteBody),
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
        final result = await repo.delete(trip.id);
        if (!mounted) return;
        result.fold(
          onSuccess: (_) {
            refreshTripLists(ref);
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.tripDeletedMessage)));
            context.go(AppRoutes.trips);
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
                        subtitle: Text(leaveDate.toIso()),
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

class _PeopleTab extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return participantsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(failureMessage(error)),
            FilledButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
      data: (participants) {
        if (participants.isEmpty) {
          return Center(child: Text(l10n.participantsEmpty));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: participants.length,
          itemBuilder: (context, index) {
            final participant = participants[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: participant.hasLeft
                      ? Theme.of(context).colorScheme.surfaceContainerHighest
                      : Theme.of(context).colorScheme.primaryContainer,
                  child: Text(participant.displayName.characters.first),
                ),
                title: Text(participant.displayName),
                subtitle: MultiLineListSubtitle(
                  lines: [
                    if (participant.hasLeft)
                      l10n.participantLeftUntil(participant.leftOn!.toIso()),
                    if (participant.note != null &&
                        participant.note!.trim().isNotEmpty)
                      participant.note!,
                  ],
                ),
                trailing: PopupMenuButton<_ParticipantAction>(
                  onSelected: (action) =>
                      onAction(participant, participants, action),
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
              ),
            );
          },
        );
      },
    );
  }
}

class _ExpensesTab extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tripCurrencies =
        ref.watch(tripCurrenciesProvider(trip.id)).asData?.value ?? [];

    return expensesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(failureMessage(error)),
            FilledButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
      data: (expenses) {
        if (expenses.isEmpty) {
          return Center(child: Text(l10n.expensesEmpty));
        }
        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: expenses.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final expense = expenses[index];
            final payer = participants
                .where((p) => p.id == expense.payerParticipantId)
                .map((p) => p.displayName)
                .firstOrNull;
            final categoryName = categories
                .where((c) => c.id == expense.categoryId)
                .map((c) => categoryLabel(l10n, c.nameKey))
                .firstOrNull;
            final minor = minorUnitForTripCurrency(
              currencyCode: expense.currencyCode,
              tripCurrencies: tripCurrencies,
              fallbackMinorUnit: trip.currencyMinorUnit,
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
              title: Row(
                children: [
                  Expanded(child: Text(expense.title)),
                  if (expense.isAdvance) ...[
                    const SizedBox(width: 8),
                    Chip(
                      label: Text(l10n.expenseKindAdvanceBadge),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ],
              ),
              subtitle: MultiLineListSubtitle(
                lines: [
                  ?categoryName,
                  expense.expenseDate.toIso(),
                  if (payer != null) l10n.expenseListPaidBy(payer),
                  if (expense.note != null && expense.note!.trim().isNotEmpty)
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
                        await onEdit(expense);
                      } else if (value == 'delete') {
                        await onDelete(expense);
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
              onTap: () => onEdit(expense),
            );
          },
        );
      },
    );
  }
}

enum _TripAction { archive, restore, delete }

enum _ParticipantAction { edit, leave, rejoin, delete }
