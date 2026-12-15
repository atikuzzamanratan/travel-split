import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/currency_amount.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/core/widgets/form_layout.dart';
import 'package:travelsplit/core/widgets/unsaved_changes_scope.dart';
import 'package:travelsplit/features/funds/domain/fund_deposit.dart';
import 'package:travelsplit/features/funds/presentation/funds_providers.dart';
import 'package:travelsplit/features/participants/presentation/participants_providers.dart';
import 'package:travelsplit/features/settings/presentation/settings_providers.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class FundDepositFormScreen extends ConsumerStatefulWidget {
  const FundDepositFormScreen({
    super.key,
    required this.tripId,
    this.depositId,
  });

  final String tripId;
  final String? depositId;

  bool get isEditing => depositId != null;

  @override
  ConsumerState<FundDepositFormScreen> createState() =>
      _FundDepositFormScreenState();
}

class _FundDepositFormScreenState extends ConsumerState<FundDepositFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String? _participantId;
  DateOnly _date = DateOnly.today();
  var _currencyCode = 'BDT';
  FundDeposit? _existing;
  var _loading = true;
  var _saving = false;
  var _dirty = false;

  void _markDirty() {
    if (_dirty || _loading || _saving) return;
    setState(() => _dirty = true);
  }

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_markDirty);
    _noteController.addListener(_markDirty);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final trip =
        (await ref.read(tripRepositoryProvider).getById(widget.tripId))
            .valueOrNull;
    final participants =
        (await ref
                .read(participantRepositoryProvider)
                .listByTrip(widget.tripId))
            .valueOrNull ??
        [];

    if (!mounted) return;

    if (trip == null || !trip.usesCommonFund) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).tripNotFound)),
      );
      context.pop();
      return;
    }

    _currencyCode = trip.currencyCode;
    if (participants.isNotEmpty) {
      _participantId = participants.first.id;
    }

    if (widget.isEditing) {
      final deposit =
          (await ref
                  .read(fundDepositRepositoryProvider)
                  .getById(widget.depositId!))
              .valueOrNull;
      if (!mounted) return;
      if (deposit == null) {
        setState(() => _loading = false);
        context.pop();
        return;
      }
      _existing = deposit;
      _participantId = deposit.participantId;
      _currencyCode = deposit.currencyCode;
      _date = deposit.depositDate;
      _noteController.text = deposit.note ?? '';
      final currency = SupportedCurrencies.resolve(
        deposit.currencyCode,
        custom: ref.read(customCurrenciesProvider),
      );
      _amountController.text = CurrencyAmount(
        minorUnits: deposit.amountMinor,
        currency: currency,
      ).toNormalizedDecimalString();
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
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (!_formKey.currentState!.validate() || _saving) return;
    if (_participantId == null) return;

    final currency = SupportedCurrencies.resolve(
      _currencyCode,
      custom: ref.read(customCurrenciesProvider),
    );
    final amount = CurrencyAmount.parseNormalized(
      input: _amountController.text,
      currency: currency,
    );
    if (amount.isFailure || !amount.valueOrNull!.isPositive) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.expenseAmountInvalid)),
      );
      return;
    }

    setState(() => _saving = true);
    final note = _noteController.text.trim();
    final repo = ref.read(fundDepositRepositoryProvider);

    final result = widget.isEditing
        ? await repo.update(
            FundDeposit(
              id: _existing!.id,
              tripId: _existing!.tripId,
              participantId: _participantId!,
              amountMinor: amount.valueOrNull!.minorUnits,
              currencyCode: _currencyCode,
              depositDate: _date,
              note: note.isEmpty ? null : note,
              createdAt: _existing!.createdAt,
              updatedAt: _existing!.updatedAt,
            ),
          )
        : await repo.create(
            tripId: widget.tripId,
            participantId: _participantId!,
            amountMinor: amount.valueOrNull!.minorUnits,
            currencyCode: _currencyCode,
            depositDate: _date,
            note: note.isEmpty ? null : note,
          );

    if (!mounted) return;
    setState(() {
      _saving = false;
      _dirty = false;
    });

    result.fold(
      onSuccess: (_) {
        ref.invalidate(fundDepositsByTripProvider(widget.tripId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.fundDepositSaved)),
        );
        context.pop();
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureMessage(failure))),
        );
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
            widget.isEditing
                ? l10n.fundDepositEditTitle
                : l10n.fundDepositCreateTitle,
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final participants = participantsAsync.asData?.value ?? [];
    final tripCurrencies =
        ref.watch(tripCurrenciesProvider(widget.tripId)).asData?.value ?? [];
    final custom = ref.watch(customCurrenciesProvider);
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
            widget.isEditing
                ? l10n.fundDepositEditTitle
                : l10n.fundDepositCreateTitle,
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: FormLayout.edgePadding,
            children: [
              InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.fundDepositMemberLabel,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _participantId,
                    items: [
                      for (final p in participants)
                        DropdownMenuItem(
                          value: p.id,
                          child: Text(p.displayName),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      _participantId = value;
                      _dirty = true;
                    }),
                  ),
                ),
              ),
              FormLayout.fieldGap,
              InputDecorator(
                decoration: InputDecoration(labelText: l10n.tripCurrencyLabel),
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
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _currencyCode = value;
                        _dirty = true;
                      });
                    },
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
                      '${l10n.expenseAmountLabel} (${SupportedCurrencies.resolve(_currencyCode, custom: custom).displayMark})',
                ),
                validator: (value) {
                  final parsed = CurrencyAmount.parseNormalized(
                    input: value ?? '',
                    currency: SupportedCurrencies.resolve(
                      _currencyCode,
                      custom: custom,
                    ),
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
                controller: _noteController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.tripNotesLabel),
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
                              await UnsavedChangesScope.confirmDiscard(
                            context,
                          );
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
