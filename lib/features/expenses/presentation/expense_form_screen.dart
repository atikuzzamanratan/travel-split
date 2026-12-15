import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/currency_amount.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/percent_parsing.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/app_failure.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/errors/result.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/expenses/domain/expense.dart';
import 'package:travelsplit/features/expenses/domain/expense_split_calculator.dart';
import 'package:travelsplit/features/expenses/domain/split_allocation.dart';
import 'package:travelsplit/features/expenses/domain/split_method.dart';
import 'package:travelsplit/features/expenses/presentation/category_labels.dart';
import 'package:travelsplit/features/expenses/presentation/expenses_providers.dart';
import 'package:travelsplit/features/participants/domain/participant.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, required this.tripId, this.expenseId});

  final String tripId;
  final String? expenseId;

  bool get isEditing => expenseId != null;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  static const _calculator = ExpenseSplitCalculator();

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _exactControllers = <String, TextEditingController>{};
  final _percentControllers = <String, TextEditingController>{};
  final _weightControllers = <String, TextEditingController>{};

  DateOnly _date = DateOnly.today();
  String? _categoryId;
  String? _payerId;
  SplitMethod _method = SplitMethod.equal;
  final Set<String> _selectedParticipantIds = {};
  Expense? _existing;
  var _loading = true;
  var _saving = false;
  String? _splitError;
  var _tripCurrencyCode = 'BDT';
  var _tripMinorUnit = 2;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final tripResult = await ref
        .read(tripRepositoryProvider)
        .getById(widget.tripId);
    final participantsResult = await ref
        .read(participantRepositoryProvider)
        .listByTrip(widget.tripId);
    final categoriesResult = await ref
        .read(expenseCategoryRepositoryProvider)
        .listAll();

    if (!mounted) return;

    final participants = participantsResult.valueOrNull ?? [];
    final categories = categoriesResult.valueOrNull ?? [];
    final trip = tripResult.valueOrNull;

    if (participants.isEmpty) {
      setState(() => _loading = false);
      final l10n = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.participantsNeededTitle),
          content: Text(l10n.participantsNeededBody),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.commonOk),
            ),
          ],
        ),
      );
      if (mounted) context.pop();
      return;
    }

    if (trip != null) {
      _tripCurrencyCode = trip.currencyCode;
      _tripMinorUnit = trip.currencyMinorUnit;
    }
    _categoryId ??= categories.isEmpty ? null : categories.first.id;
    _payerId ??= participants.first.id;
    _selectedParticipantIds
      ..clear()
      ..addAll(participants.map((p) => p.id));
    _ensureControllers(participants);

    if (widget.isEditing) {
      final expense =
          (await ref.read(expenseRepositoryProvider).getById(widget.expenseId!))
              .valueOrNull;
      if (!mounted) return;
      if (expense == null) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).expenseNotFound)),
        );
        context.pop();
        return;
      }
      final currency = CurrencyDefinition(
        code: expense.currencyCode,
        minorUnit: _tripMinorUnit,
      );
      _existing = expense;
      _titleController.text = expense.title;
      _amountController.text = CurrencyAmount(
        minorUnits: expense.amountMinor,
        currency: currency,
      ).toNormalizedDecimalString();
      _date = expense.expenseDate;
      _categoryId = expense.categoryId;
      _payerId = expense.payerParticipantId;
      _method = expense.splitMethod;
      _noteController.text = expense.note ?? '';
      _selectedParticipantIds
        ..clear()
        ..addAll(expense.allocations.map((a) => a.participantId));
      for (final allocation in expense.allocations) {
        _exactControllers[allocation.participantId]?.text = CurrencyAmount(
          minorUnits: allocation.amountMinor,
          currency: currency,
        ).toNormalizedDecimalString();
        _weightControllers[allocation.participantId]?.text = '1';
      }
    }

    setState(() => _loading = false);
  }

  void _ensureControllers(List<Participant> participants) {
    for (final participant in participants) {
      _exactControllers.putIfAbsent(participant.id, TextEditingController.new);
      _percentControllers.putIfAbsent(
        participant.id,
        TextEditingController.new,
      );
      _weightControllers.putIfAbsent(
        participant.id,
        () => TextEditingController(text: '1'),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    for (final c in _exactControllers.values) {
      c.dispose();
    }
    for (final c in _percentControllers.values) {
      c.dispose();
    }
    for (final c in _weightControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  CurrencyDefinition get _currency =>
      CurrencyDefinition(code: _tripCurrencyCode, minorUnit: _tripMinorUnit);

  Result<List<SplitAllocation>> _computeSplit({
    required int totalMinor,
    required List<Participant> selected,
  }) {
    final ids = [for (final p in selected) p.id];
    switch (_method) {
      case SplitMethod.equal:
        return _calculator.splitEqual(
          totalMinor: totalMinor,
          participantIds: ids,
        );
      case SplitMethod.exact:
        final amounts = <String, int>{};
        for (final p in selected) {
          final parsed = CurrencyAmount.parseNormalized(
            input: _exactControllers[p.id]?.text ?? '',
            currency: _currency,
          );
          if (parsed.isFailure) {
            return Failure(parsed.failureOrNull!);
          }
          amounts[p.id] = parsed.valueOrNull!.minorUnits;
        }
        return _calculator.splitExact(
          totalMinor: totalMinor,
          amountsByParticipantId: amounts,
        );
      case SplitMethod.percentage:
        final percents = <String, int>{};
        for (final p in selected) {
          final parsed = parsePercentHundredths(
            _percentControllers[p.id]?.text ?? '',
          );
          if (parsed.isFailure) {
            return Failure(parsed.failureOrNull!);
          }
          percents[p.id] = parsed.valueOrNull!;
        }
        return _calculator.splitPercentage(
          totalMinor: totalMinor,
          percentHundredthsByParticipantId: percents,
        );
      case SplitMethod.weighted:
        final weights = <String, int>{};
        for (final p in selected) {
          final weight = int.tryParse(
            _weightControllers[p.id]?.text.trim() ?? '',
          );
          if (weight == null) {
            return const Failure(
              ValidationFailure('Enter whole-number shares.'),
            );
          }
          weights[p.id] = weight;
        }
        return _calculator.splitWeighted(
          totalMinor: totalMinor,
          weightsByParticipantId: weights,
        );
    }
  }

  List<SplitAllocation>? _preview({
    required int totalMinor,
    required List<Participant> participants,
  }) {
    final selected = participants
        .where((p) => _selectedParticipantIds.contains(p.id))
        .toList(growable: false);
    if (selected.isEmpty || totalMinor <= 0) {
      _splitError = null;
      return null;
    }
    return _computeSplit(totalMinor: totalMinor, selected: selected).fold(
      onSuccess: (allocations) {
        _splitError = null;
        return allocations;
      },
      onFailure: (failure) {
        _splitError = failure.message;
        return null;
      },
    );
  }

  Future<void> _save(List<Participant> participants) async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate() || _saving) return;
    if (_categoryId == null || _payerId == null) return;

    final amount = CurrencyAmount.parseNormalized(
      input: _amountController.text,
      currency: _currency,
    );
    if (amount.isFailure || !amount.valueOrNull!.isPositive) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.expenseAmountRequired)));
      return;
    }

    final allocations = _preview(
      totalMinor: amount.valueOrNull!.minorUnits,
      participants: participants,
    );
    if (allocations == null) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_splitError ?? l10n.expenseSelectPeople)),
      );
      return;
    }

    setState(() => _saving = true);
    final note = _noteController.text.trim();
    final repo = ref.read(expenseRepositoryProvider);
    final result = widget.isEditing
        ? await repo.update(
            Expense(
              id: _existing!.id,
              tripId: widget.tripId,
              title: _titleController.text.trim(),
              amountMinor: amount.valueOrNull!.minorUnits,
              currencyCode: _tripCurrencyCode,
              expenseDate: _date,
              categoryId: _categoryId!,
              payerParticipantId: _payerId!,
              splitMethod: _method,
              note: note.isEmpty ? null : note,
              allocations: allocations,
              createdAt: _existing!.createdAt,
              updatedAt: _existing!.updatedAt,
            ),
          )
        : await repo.create(
            tripId: widget.tripId,
            title: _titleController.text.trim(),
            amountMinor: amount.valueOrNull!.minorUnits,
            currencyCode: _tripCurrencyCode,
            expenseDate: _date,
            categoryId: _categoryId!,
            payerParticipantId: _payerId!,
            splitMethod: _method,
            allocations: allocations,
            note: note.isEmpty ? null : note,
          );

    if (!mounted) return;
    setState(() => _saving = false);

    result.fold(
      onSuccess: (_) {
        ref.invalidate(expensesByTripProvider(widget.tripId));
        if (widget.isEditing) {
          ref.invalidate(expenseProvider(widget.expenseId!));
        }
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.expenseSaved)));
        context.pop();
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
      },
    );
  }

  String _methodLabel(AppLocalizations l10n, SplitMethod method) {
    return switch (method) {
      SplitMethod.equal => l10n.splitEqual,
      SplitMethod.exact => l10n.splitExact,
      SplitMethod.percentage => l10n.splitPercentage,
      SplitMethod.weighted => l10n.splitWeighted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tripAsync = ref.watch(tripProvider(widget.tripId));
    final participantsAsync = ref.watch(
      participantsByTripProvider(widget.tripId),
    );
    final categoriesAsync = ref.watch(expenseCategoriesProvider);

    if (_loading ||
        tripAsync.isLoading ||
        participantsAsync.isLoading ||
        categoriesAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? l10n.expenseEditTitle : l10n.expenseCreateTitle,
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final trip = tripAsync.asData?.value;
    final participants = participantsAsync.asData?.value ?? [];
    final categories = categoriesAsync.asData?.value ?? [];
    if (trip != null) {
      _tripCurrencyCode = trip.currencyCode;
      _tripMinorUnit = trip.currencyMinorUnit;
    }
    _ensureControllers(participants);

    final amountParsed = CurrencyAmount.parseNormalized(
      input: _amountController.text.trim().isEmpty
          ? '0'
          : _amountController.text,
      currency: _currency,
    );
    final totalMinor = amountParsed.valueOrNull?.minorUnits ?? 0;
    final preview = totalMinor > 0
        ? _preview(totalMinor: totalMinor, participants: participants)
        : null;
    final previewSum = preview?.fold<int>(0, (s, a) => s + a.amountMinor) ?? 0;
    final remaining = totalMinor - previewSum;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? l10n.expenseEditTitle : l10n.expenseCreateTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.expenseTitleLabel),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.expenseTitleRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: '${l10n.expenseAmountLabel} ($_tripCurrencyCode)',
              ),
              onChanged: (_) => setState(() {}),
              validator: (value) {
                final parsed = CurrencyAmount.parseNormalized(
                  input: value ?? '',
                  currency: _currency,
                );
                if (parsed.isFailure || !parsed.valueOrNull!.isPositive) {
                  return l10n.expenseAmountInvalid;
                }
                return null;
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.expenseDateLabel),
              subtitle: Text(_date.toIso()),
              trailing: IconButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(_date.year, _date.month, _date.day),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _date = DateOnly.fromDateTime(picked));
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined),
              ),
            ),
            if (categories.isNotEmpty) ...[
              InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.expenseCategoryLabel,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _categoryId,
                    items: [
                      for (final category in categories)
                        DropdownMenuItem(
                          value: category.id,
                          child: Text(categoryLabel(l10n, category.nameKey)),
                        ),
                    ],
                    onChanged: (value) => setState(() => _categoryId = value),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.expensePayerLabel),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _payerId,
                  items: [
                    for (final participant in participants)
                      DropdownMenuItem(
                        value: participant.id,
                        child: Text(participant.displayName),
                      ),
                  ],
                  onChanged: (value) => setState(() => _payerId = value),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.expenseSplitMethodLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final method in SplitMethod.values)
                  ChoiceChip(
                    label: Text(_methodLabel(l10n, method)),
                    selected: _method == method,
                    onSelected: (_) => setState(() => _method = method),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(switch (_method) {
              SplitMethod.exact => l10n.splitExactHint,
              SplitMethod.percentage => l10n.splitPercentageHint,
              SplitMethod.weighted => l10n.splitWeightedHint,
              SplitMethod.equal => l10n.expenseSplitAmongLabel,
            }, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            for (final participant in participants)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    value: _selectedParticipantIds.contains(participant.id),
                    onChanged: (checked) {
                      setState(() {
                        if (checked == true) {
                          _selectedParticipantIds.add(participant.id);
                        } else {
                          _selectedParticipantIds.remove(participant.id);
                        }
                      });
                    },
                  ),
                  Expanded(child: Text(participant.displayName)),
                  if (_selectedParticipantIds.contains(participant.id) &&
                      _method != SplitMethod.equal)
                    SizedBox(
                      width: 88,
                      child: TextField(
                        controller: switch (_method) {
                          SplitMethod.exact =>
                            _exactControllers[participant.id],
                          SplitMethod.percentage =>
                            _percentControllers[participant.id],
                          SplitMethod.weighted =>
                            _weightControllers[participant.id],
                          SplitMethod.equal => null,
                        },
                        keyboardType: _method == SplitMethod.weighted
                            ? TextInputType.number
                            : const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                        decoration: InputDecoration(
                          isDense: true,
                          suffixText: _method == SplitMethod.percentage
                              ? l10n.splitPercentLabel
                              : null,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 12),
            Text(
              l10n.expenseAllocationPreview,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (preview == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  _splitError ?? l10n.expenseSelectPeople,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              )
            else ...[
              for (final allocation in preview)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    participants
                        .firstWhere((p) => p.id == allocation.participantId)
                        .displayName,
                  ),
                  trailing: Text(
                    CurrencyAmount(
                      minorUnits: allocation.amountMinor,
                      currency: _currency,
                    ).toNormalizedDecimalString(),
                  ),
                ),
              Text(
                remaining == 0
                    ? l10n.expenseAllocationBalanced
                    : l10n.expenseAllocationRemaining(
                        CurrencyAmount(
                          minorUnits: remaining.abs(),
                          currency: _currency,
                        ).toNormalizedDecimalString(),
                      ),
                style: TextStyle(
                  color: remaining == 0
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              decoration: InputDecoration(labelText: l10n.expenseNoteLabel),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving || preview == null || remaining != 0
                  ? null
                  : () => _save(participants),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.commonSave),
            ),
            TextButton(
              onPressed: _saving ? null : () => context.pop(),
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      ),
    );
  }
}
