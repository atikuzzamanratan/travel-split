import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/settings/presentation/settings_providers.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/presentation/trips_providers.dart';

class TripFormScreen extends ConsumerStatefulWidget {
  const TripFormScreen({super.key, this.tripId});

  final String? tripId;

  bool get isEditing => tripId != null;

  @override
  ConsumerState<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends ConsumerState<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _destinationController = TextEditingController();
  final _notesController = TextEditingController();

  CurrencyDefinition _currency = CurrencyDefinition.bdt;
  DateOnly? _startDate;
  DateOnly? _endDate;
  Trip? _existing;
  var _loadingExisting = false;
  var _saving = false;
  var _didInitDefaults = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitDefaults) {
      return;
    }
    _didInitDefaults = true;

    if (!widget.isEditing) {
      final repo = ref.read(sharedPreferencesSettingsRepositoryProvider);
      _currency = SupportedCurrencies.byCode(
        repo.readDefaultCurrencyCodeSync(),
      );
    } else {
      _loadingExisting = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
    }
  }

  Future<void> _loadExisting() async {
    final result = await ref
        .read(tripRepositoryProvider)
        .getById(widget.tripId!);
    if (!mounted) return;

    result.fold(
      onSuccess: (trip) {
        if (trip == null) {
          setState(() => _loadingExisting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).tripNotFound)),
          );
          context.pop();
          return;
        }
        setState(() {
          _existing = trip;
          _nameController.text = trip.name;
          _destinationController.text = trip.destination ?? '';
          _notesController.text = trip.notes ?? '';
          _currency = CurrencyDefinition(
            code: trip.currencyCode,
            minorUnit: trip.currencyMinorUnit,
          );
          _startDate = trip.startDate;
          _endDate = trip.endDate;
          _loadingExisting = false;
        });
      },
      onFailure: (failure) {
        setState(() => _loadingExisting = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
        context.pop();
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart
        ? (_startDate?.toUtcDateTime() ?? DateTime.now())
        : (_endDate?.toUtcDateTime() ??
              _startDate?.toUtcDateTime() ??
              DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      final value = DateOnly.fromDateTime(picked);
      if (isStart) {
        _startDate = value;
        if (_endDate != null && _endDate!.compareTo(value) < 0) {
          _endDate = value;
        }
      } else {
        _endDate = value;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;

    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(tripRepositoryProvider);

    final destination = _destinationController.text.trim();
    final notes = _notesController.text.trim();

    final result = widget.isEditing
        ? await repo.update(
            Trip(
              id: _existing!.id,
              name: _nameController.text.trim(),
              destination: destination.isEmpty ? null : destination,
              startDate: _startDate,
              endDate: _endDate,
              currencyCode: _currency.code,
              currencyMinorUnit: _currency.minorUnit,
              notes: notes.isEmpty ? null : notes,
              status: _existing!.status,
              createdAt: _existing!.createdAt,
              updatedAt: _existing!.updatedAt,
            ),
          )
        : await repo.create(
            name: _nameController.text.trim(),
            currencyCode: _currency.code,
            currencyMinorUnit: _currency.minorUnit,
            destination: destination.isEmpty ? null : destination,
            startDate: _startDate,
            endDate: _endDate,
            notes: notes.isEmpty ? null : notes,
          );

    if (!mounted) return;
    setState(() => _saving = false);

    await result.fold(
      onSuccess: (trip) async {
        refreshTripLists(ref);
        ref.invalidate(tripProvider(trip.id));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.tripSaved)));
        if (widget.isEditing) {
          context.pop();
        } else {
          context.pop();
          context.push('/trips/${trip.id}');
        }
      },
      onFailure: (failure) async {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage(failure))));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_loadingExisting) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.isEditing ? l10n.tripEditTitle : l10n.tripCreateTitle,
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final currencies = [
      ...SupportedCurrencies.all,
      if (!SupportedCurrencies.all.any((c) => c.code == _currency.code))
        _currency,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? l10n.tripEditTitle : l10n.tripCreateTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.tripNameLabel),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.tripNameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _destinationController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.tripDestinationLabel),
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.tripCurrencyLabel),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _currency.code,
                  items: [
                    for (final currency in currencies)
                      DropdownMenuItem(
                        value: currency.code,
                        child: Text(
                          '${currency.code} (${currency.minorUnit} dp)',
                        ),
                      ),
                  ],
                  onChanged: (code) {
                    if (code == null) return;
                    setState(
                      () => _currency = SupportedCurrencies.byCode(code),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.tripStartDateLabel),
              subtitle: Text(_startDate?.toIso() ?? l10n.commonOptional),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_startDate != null)
                    IconButton(
                      onPressed: () => setState(() => _startDate = null),
                      icon: const Icon(Icons.clear),
                    ),
                  IconButton(
                    onPressed: () => _pickDate(isStart: true),
                    icon: const Icon(Icons.calendar_today_outlined),
                  ),
                ],
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.tripEndDateLabel),
              subtitle: Text(_endDate?.toIso() ?? l10n.commonOptional),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_endDate != null)
                    IconButton(
                      onPressed: () => setState(() => _endDate = null),
                      icon: const Icon(Icons.clear),
                    ),
                  IconButton(
                    onPressed: () => _pickDate(isStart: false),
                    icon: const Icon(Icons.calendar_today_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.tripNotesLabel),
            ),
            const SizedBox(height: 24),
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
