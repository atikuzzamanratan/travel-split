import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/currency_amount.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/money_format.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/core/widgets/form_layout.dart';
import 'package:travelsplit/core/widgets/unsaved_changes_scope.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';
import 'package:travelsplit/features/balances/presentation/balances_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settlements/domain/settlement.dart';
import 'package:travelsplit/features/settlements/domain/settlement_validator.dart';
import 'package:travelsplit/features/settlements/presentation/settlements_providers.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class SettlementFormScreen extends ConsumerStatefulWidget {
  const SettlementFormScreen({
    super.key,
    required this.tripId,
    this.settlementId,
    this.prefillFromId,
    this.prefillToId,
    this.prefillAmountMinor,
    this.prefillCurrencyCode,
  });

  final String tripId;
  final String? settlementId;
  final String? prefillFromId;
  final String? prefillToId;
  final int? prefillAmountMinor;
  final String? prefillCurrencyCode;

  bool get isEditing => settlementId != null;

  @override
  ConsumerState<SettlementFormScreen> createState() =>
      _SettlementFormScreenState();
}

class _SettlementFormScreenState extends ConsumerState<SettlementFormScreen> {
  static const _validator = SettlementValidator();

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _methodController = TextEditingController();

  String? _fromId;
  String? _toId;
  DateOnly _date = DateOnly.today();
  Settlement? _existing;
  var _loading = true;
  var _saving = false;
  var _dirty = false;
  var _currencyCode = 'BDT';
  var _minorUnit = 2;

  void _markDirty() {
    if (_dirty || _loading || _saving) return;
    setState(() => _dirty = true);
  }

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_markDirty);
    _noteController.addListener(_markDirty);
    _methodController.addListener(_markDirty);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final trip = (await ref.read(tripRepositoryProvider).getById(widget.tripId))
        .valueOrNull;
    final participants =
        (await ref
                .read(participantRepositoryProvider)
                .listByTrip(widget.tripId))
            .valueOrNull ??
        [];

    if (!mounted) return;

    final tripCurrencies =
        (await ref
                .read(tripCurrencyRepositoryProvider)
                .listByTrip(widget.tripId))
            .valueOrNull ??
        [];

    if (trip != null) {
      _currencyCode =
          widget.prefillCurrencyCode?.toUpperCase() ?? trip.currencyCode;
      _minorUnit = trip.currencyMinorUnit;
    } else if (widget.prefillCurrencyCode != null) {
      _currencyCode = widget.prefillCurrencyCode!.toUpperCase();
    }
    for (final currency in tripCurrencies) {
      if (currency.currencyCode == _currencyCode) {
        _minorUnit = currency.currencyMinorUnit;
        break;
      }
    }

    if (participants.length < 2) {
      setState(() => _loading = false);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.participantsNeededTitle),
          content: Text(l10n.settleNeedTwoPeople),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.commonOk),
            ),
          ],
        ),
      );
      if (mounted) context.pop();
      return;
    }

    _fromId = widget.prefillFromId ?? participants.first.id;
    _toId =
        widget.prefillToId ??
        participants.firstWhere((p) => p.id != _fromId).id;

    if (widget.prefillAmountMinor != null) {
      _amountController.text = formatMinorUnits(
        minorUnits: widget.prefillAmountMinor!,
        currencyCode: _currencyCode,
        minorUnit: _minorUnit,
      );
    }

    if (widget.isEditing) {
      final settlements =
          (await ref
                  .read(settlementRepositoryProvider)
                  .listByTrip(widget.tripId))
              .valueOrNull ??
          [];
      final existing = settlements
          .where((s) => s.id == widget.settlementId)
          .firstOrNull;
      if (!mounted) return;
      if (existing == null) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).settleNotFound)),
        );
        context.pop();
        return;
      }
      _existing = existing;
      _fromId = existing.fromParticipantId;
      _toId = existing.toParticipantId;
      _currencyCode = existing.currencyCode;
      _date = existing.settlementDate;
      _noteController.text = existing.note ?? '';
      _methodController.text = existing.paymentMethodLabel ?? '';
      for (final currency in tripCurrencies) {
        if (currency.currencyCode == _currencyCode) {
          _minorUnit = currency.currencyMinorUnit;
          break;
        }
      }
      _amountController.text = formatMinorUnits(
        minorUnits: existing.amountMinor,
        currencyCode: _currencyCode,
        minorUnit: _minorUnit,
      );
    }

    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _amountController
      ..removeListener(_markDirty)
      ..dispose();
    _noteController
      ..removeListener(_markDirty)
      ..dispose();
    _methodController
      ..removeListener(_markDirty)
      ..dispose();
    super.dispose();
  }

  CurrencyDefinition get _currency =>
      SupportedCurrencies.byCode(_currencyCode);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate() || _saving) return;
    if (_fromId == null || _toId == null) return;

    final amount = CurrencyAmount.parseNormalized(
      input: _amountController.text,
      currency: _currency,
    );
    if (amount.isFailure || !amount.valueOrNull!.isPositive) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.expenseAmountInvalid)));
      return;
    }

    final summary = await ref.read(
      tripBalanceSummaryForCurrencyProvider(
        CurrencyBalanceKey(widget.tripId, _currencyCode),
      ).future,
    );
    if (!mounted) return;
    var balances = summary.balances;
    if (widget.isEditing && _existing != null) {
      balances = [
        for (final b in balances)
          if (b.participantId == _existing!.fromParticipantId)
            ParticipantBalance(
              participantId: b.participantId,
              paidMinor: b.paidMinor,
              shareMinor: b.shareMinor,
              settlementSentMinor:
                  b.settlementSentMinor - _existing!.amountMinor,
              settlementReceivedMinor: b.settlementReceivedMinor,
              netMinor: b.netMinor - _existing!.amountMinor,
            )
          else if (b.participantId == _existing!.toParticipantId)
            ParticipantBalance(
              participantId: b.participantId,
              paidMinor: b.paidMinor,
              shareMinor: b.shareMinor,
              settlementSentMinor: b.settlementSentMinor,
              settlementReceivedMinor:
                  b.settlementReceivedMinor - _existing!.amountMinor,
              netMinor: b.netMinor + _existing!.amountMinor,
            )
          else
            b,
      ];
    }

    final validation = _validator.validate(
      balances: balances,
      fromParticipantId: _fromId!,
      toParticipantId: _toId!,
      amountMinor: amount.valueOrNull!.minorUnits,
    );
    if (validation.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failureMessage(validation.failureOrNull!))),
      );
      return;
    }

    setState(() => _saving = true);
    final note = _noteController.text.trim();
    final method = _methodController.text.trim();
    final repo = ref.read(settlementRepositoryProvider);

    final result = widget.isEditing
        ? await repo.update(
            Settlement(
              id: _existing!.id,
              tripId: widget.tripId,
              fromParticipantId: _fromId!,
              toParticipantId: _toId!,
              amountMinor: amount.valueOrNull!.minorUnits,
              currencyCode: _currencyCode,
              settlementDate: _date,
              note: note.isEmpty ? null : note,
              paymentMethodLabel: method.isEmpty ? null : method,
              createdAt: _existing!.createdAt,
              updatedAt: _existing!.updatedAt,
            ),
          )
        : await repo.create(
            tripId: widget.tripId,
            fromParticipantId: _fromId!,
            toParticipantId: _toId!,
            amountMinor: amount.valueOrNull!.minorUnits,
            currencyCode: _currencyCode,
            settlementDate: _date,
            note: note.isEmpty ? null : note,
            paymentMethodLabel: method.isEmpty ? null : method,
          );

    if (!mounted) return;
    setState(() {
      _saving = false;
      _dirty = false;
    });

    result.fold(
      onSuccess: (_) {
        ref.invalidate(settlementsByTripProvider(widget.tripId));
        ref.invalidate(multiCurrencyBalanceSummaryProvider(widget.tripId));
        ref.invalidate(tripBalanceSummaryProvider(widget.tripId));
        ref.invalidate(settlementSuggestionsProvider(widget.tripId));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.settleSaved)));
        context.pop();
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final participantsAsync = ref.watch(
      participantsByTripProvider(widget.tripId),
    );
    final tripAsync = ref.watch(tripProvider(widget.tripId));

    if (_loading || participantsAsync.isLoading || tripAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? l10n.settleEditTitle : l10n.settleCreateTitle,
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final participants = participantsAsync.asData?.value ?? [];
    final currenciesAsync = ref.watch(tripCurrenciesProvider(widget.tripId));
    final tripCurrencies = currenciesAsync.asData?.value ?? [];
    final currencyCodes = {
      _currencyCode,
      for (final c in tripCurrencies) c.currencyCode,
      if (tripAsync.asData?.value != null)
        tripAsync.asData!.value!.currencyCode,
    }.toList()
      ..sort();

    return UnsavedChangesScope(
      isDirty: _dirty,
      child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? l10n.settleEditTitle : l10n.settleCreateTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: FormLayout.edgePadding,
          children: [
            Text(
              l10n.settleRecordedLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            FormLayout.sectionGap,
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.settleCurrencyFilter),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: currencyCodes.contains(_currencyCode)
                      ? _currencyCode
                      : currencyCodes.firstOrNull,
                  items: [
                    for (final code in currencyCodes)
                      DropdownMenuItem(value: code, child: Text(code)),
                  ],
                  onChanged: widget.isEditing
                      ? null
                      : (value) {
                          if (value == null) return;
                          setState(() {
                            _dirty = true;
                            _currencyCode = value;
                            for (final currency in tripCurrencies) {
                              if (currency.currencyCode == value) {
                                _minorUnit = currency.currencyMinorUnit;
                                break;
                              }
                            }
                          });
                        },
                ),
              ),
            ),
            FormLayout.fieldGap,
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.settleFromLabel),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _fromId,
                  items: [
                    for (final p in participants)
                      DropdownMenuItem(value: p.id, child: Text(p.displayName)),
                  ],
                  onChanged: (value) => setState(() {
                    _fromId = value;
                    _dirty = true;
                  }),
                ),
              ),
            ),
            FormLayout.fieldGap,
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.settleToLabel),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _toId,
                  items: [
                    for (final p in participants)
                      DropdownMenuItem(value: p.id, child: Text(p.displayName)),
                  ],
                  onChanged: (value) => setState(() {
                    _toId = value;
                    _dirty = true;
                  }),
                ),
              ),
            ),
            FormLayout.fieldGap,
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText:
                    '${l10n.expenseAmountLabel} (${SupportedCurrencies.symbolFor(_currencyCode)})',
              ),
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
            FormLayout.fieldGap,
            FormDateField(
              label: l10n.expenseDateLabel,
              value: DateDisplay.format(_date),
              onPick: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime(_date.year, _date.month, _date.day),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() {
                    _date = DateOnly.fromDateTime(picked);
                    _dirty = true;
                  });
                }
              },
            ),
            FormLayout.fieldGap,
            TextFormField(
              controller: _methodController,
              decoration: InputDecoration(labelText: l10n.settleMethodLabel),
            ),
            FormLayout.fieldGap,
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.expenseNoteLabel),
            ),
            FormLayout.sectionGap,
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.commonSave),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _saving
                  ? null
                  : () async {
                      if (_dirty) {
                        final discard =
                            await UnsavedChangesScope.confirmDiscard(context);
                        if (!context.mounted || !discard) return;
                        setState(() => _dirty = false);
                      }
                      if (context.mounted) context.pop();
                    },
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
