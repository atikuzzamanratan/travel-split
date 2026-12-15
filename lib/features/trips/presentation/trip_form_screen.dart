import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/currency/currency_definition.dart';
import 'package:travelsplit/core/currency/supported_currencies.dart';
import 'package:travelsplit/core/database/database_providers.dart';
import 'package:travelsplit/core/errors/failure_message.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/core/widgets/form_layout.dart';
import 'package:travelsplit/core/widgets/unsaved_changes_scope.dart';
import 'package:travelsplit/features/settings/presentation/settings_providers.dart';
import 'package:travelsplit/features/trips/data/trip_cover_store.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';
import 'package:travelsplit/features/trips/domain/trip_currency.dart';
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
  final _picker = ImagePicker();

  CurrencyDefinition _currency = CurrencyDefinition.bdt;
  FundingModel _fundingModel = FundingModel.payAsYouGo;
  DateOnly? _startDate;
  DateOnly? _endDate;
  Trip? _existing;
  String? _coverPath;
  String? _pendingCoverPath;
  var _clearCover = false;
  var _loadingExisting = false;
  var _saving = false;
  var _didInitDefaults = false;
  var _dirty = false;

  void _markDirty() {
    if (_dirty || _loadingExisting || _saving) return;
    setState(() => _dirty = true);
  }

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
          _currency = SupportedCurrencies.byCode(trip.currencyCode);
          _fundingModel = trip.fundingModel;
          _startDate = trip.startDate;
          _endDate = trip.endDate;
          _coverPath = trip.coverImagePath;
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
  void initState() {
    super.initState();
    _nameController.addListener(_markDirty);
    _destinationController.addListener(_markDirty);
    _notesController.addListener(_markDirty);
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_markDirty)
      ..dispose();
    _destinationController
      ..removeListener(_markDirty)
      ..dispose();
    _notesController
      ..removeListener(_markDirty)
      ..dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (file == null || !mounted) return;
    setState(() {
      _pendingCoverPath = file.path;
      _clearCover = false;
      _dirty = true;
    });
  }

  void _removeCover() {
    setState(() {
      _pendingCoverPath = null;
      _clearCover = true;
      _coverPath = null;
      _dirty = true;
    });
  }

  Future<void> _addTripCurrency(
    BuildContext context,
    List<CurrencyDefinition> currencies,
  ) async {
    final l10n = AppLocalizations.of(context);
    final tripId = widget.tripId;
    if (tripId == null) return;

    final existing =
        ref.read(tripCurrenciesProvider(tripId)).asData?.value ?? [];
    final existingCodes = {for (final c in existing) c.currencyCode};
    final available = [
      for (final currency in currencies)
        if (!existingCodes.contains(currency.code)) currency,
    ];
    if (available.isEmpty) return;

    final selected = await showDialog<CurrencyDefinition>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.tripCurrenciesAdd),
        children: [
          for (final currency in available)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, currency),
              child: Text(
                currency.hasSymbol
                    ? '${currency.displayMark} ${currency.code}'
                    : currency.code,
              ),
            ),
        ],
      ),
    );
    if (selected == null || !mounted) return;

    final result = await ref.read(tripCurrencyRepositoryProvider).add(
          tripId: tripId,
          currencyCode: selected.code,
          currencyMinorUnit: selected.minorUnit,
          symbol: selected.hasSymbol ? selected.symbol : null,
        );
    if (!mounted) return;
    result.fold(
      onSuccess: (_) {
        ref.invalidate(tripCurrenciesProvider(tripId));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.tripCurrencyAdded)),
        );
      },
      onFailure: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failureMessage(failure))),
        );
      },
    );
  }

  String? get _previewCoverPath => _pendingCoverPath ?? _coverPath;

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
      _dirty = true;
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
              coverImagePath: _clearCover ? null : _coverPath,
              status: _existing!.status,
              fundingModel: _existing!.fundingModel,
              createdAt: _existing!.createdAt,
              updatedAt: _existing!.updatedAt,
            ),
          )
        : await repo.create(
            name: _nameController.text.trim(),
            currencyCode: _currency.code,
            currencyMinorUnit: _currency.minorUnit,
            fundingModel: _fundingModel,
            destination: destination.isEmpty ? null : destination,
            startDate: _startDate,
            endDate: _endDate,
            notes: notes.isEmpty ? null : notes,
          );

    if (!mounted) return;

    await result.fold(
      onSuccess: (trip) async {
        var saved = trip;
        await ref.read(tripCurrencyRepositoryProvider).add(
              tripId: trip.id,
              currencyCode: _currency.code,
              currencyMinorUnit: _currency.minorUnit,
              symbol: _currency.hasSymbol ? _currency.symbol : null,
            );
        if (_clearCover && _existing?.coverImagePath != null) {
          await TripCoverStore.deleteCover(_existing!.coverImagePath);
        }
        if (_pendingCoverPath != null) {
          final path = await TripCoverStore.saveCover(
            tripId: trip.id,
            sourcePath: _pendingCoverPath!,
          );
          final update = await repo.update(trip.copyWith(coverImagePath: path));
          saved = update.valueOrNull ?? trip;
        }
        if (!mounted) return;
        setState(() {
          _saving = false;
          _dirty = false;
        });
        ref.invalidate(tripCurrenciesProvider(trip.id));
        refreshTripLists(ref);
        ref.invalidate(tripProvider(saved.id));
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.tripSaved)));
        if (widget.isEditing) {
          context.pop();
        } else {
          context.pop();
          context.push('/trips/${saved.id}');
        }
      },
      onFailure: (failure) async {
        if (!mounted) return;
        setState(() => _saving = false);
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

    final catalog = ref.watch(catalogCurrenciesProvider);
    final currencies = [
      ...catalog,
      if (!catalog.any((c) => c.code == _currency.code)) _currency,
    ];
    final tripCurrencies = widget.isEditing && widget.tripId != null
        ? ref.watch(tripCurrenciesProvider(widget.tripId!)).asData?.value ??
            const <TripCurrency>[]
        : const <TripCurrency>[];
    final preview = _previewCoverPath;

    return UnsavedChangesScope(
      isDirty: _dirty,
      child: Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing ? l10n.tripEditTitle : l10n.tripCreateTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: FormLayout.edgePadding,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    backgroundImage:
                        preview != null && File(preview).existsSync()
                        ? FileImage(File(preview))
                        : null,
                    child: preview != null && File(preview).existsSync()
                        ? null
                        : Icon(
                            Icons.photo_camera_outlined,
                            size: 36,
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                  ),
                  FormLayout.sectionTitleGap,
                  Text(
                    l10n.tripCoverLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.tripCoverHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  FormLayout.sectionTitleGap,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickCover,
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: Text(l10n.tripCoverAdd),
                      ),
                      if (preview != null)
                        TextButton(
                          onPressed: _removeCover,
                          child: Text(l10n.tripCoverRemove),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            FormLayout.sectionGap,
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
            FormLayout.fieldGap,
            TextFormField(
              controller: _destinationController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.tripDestinationLabel),
            ),
            FormLayout.fieldGap,
            InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.tripDefaultCurrencyLabel,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: _currency.code,
                  items: [
                    for (final currency in currencies)
                      DropdownMenuItem(
                        value: currency.code,
                        child: Text(
                          currency.hasSymbol
                              ? '${currency.displayMark} ${currency.code}'
                              : currency.code,
                        ),
                      ),
                  ],
                  onChanged: (code) {
                    if (code == null) return;
                    setState(() {
                      _currency = SupportedCurrencies.resolve(
                        code,
                        custom: ref.read(customCurrenciesProvider),
                      );
                      _dirty = true;
                    });
                  },
                ),
              ),
            ),
            FormLayout.fieldGap,
            Text(
              l10n.tripFundingModelLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              widget.isEditing
                  ? l10n.tripFundingModelLockedHint
                  : l10n.tripFundingModelHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (widget.isEditing)
              InputChip(
                avatar: Icon(
                  _fundingModel == FundingModel.commonFund
                      ? Icons.savings_outlined
                      : Icons.payments_outlined,
                  size: 18,
                ),
                label: Text(
                  _fundingModel == FundingModel.commonFund
                      ? l10n.fundingModelCommonFund
                      : l10n.fundingModelPayAsYouGo,
                ),
              )
            else
              SegmentedButton<FundingModel>(
                segments: [
                  ButtonSegment(
                    value: FundingModel.payAsYouGo,
                    label: Text(l10n.fundingModelPayAsYouGo),
                    icon: const Icon(Icons.payments_outlined),
                  ),
                  ButtonSegment(
                    value: FundingModel.commonFund,
                    label: Text(l10n.fundingModelCommonFund),
                    icon: const Icon(Icons.savings_outlined),
                  ),
                ],
                selected: {_fundingModel},
                onSelectionChanged: (selected) {
                  setState(() {
                    _fundingModel = selected.first;
                    _dirty = true;
                  });
                },
              ),
            if (widget.isEditing) ...[
              const SizedBox(height: 16),
              Text(
                l10n.tripCurrenciesTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                l10n.tripCurrenciesHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              for (final currency in tripCurrencies)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    currency.symbol == null || currency.symbol!.trim().isEmpty
                        ? currency.currencyCode
                        : '${currency.displayMark} ${currency.currencyCode}',
                  ),
                  trailing: currency.currencyCode == _currency.code
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () async {
                            final result = await ref
                                .read(tripCurrencyRepositoryProvider)
                                .remove(
                                  tripId: widget.tripId!,
                                  currencyCode: currency.currencyCode,
                                );
                            if (!context.mounted) return;
                            result.fold(
                              onSuccess: (_) {
                                ref.invalidate(
                                  tripCurrenciesProvider(widget.tripId!),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.tripCurrencyRemoved),
                                  ),
                                );
                              },
                              onFailure: (_) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.tripCurrencyInUse),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => _addTripCurrency(context, currencies),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.tripCurrenciesAdd),
                ),
              ),
            ],
            FormLayout.fieldGap,
            FormDateField(
              label: l10n.tripStartDateLabel,
              value: _startDate == null
                  ? l10n.commonOptional
                  : DateDisplay.format(_startDate!),
              onPick: () => _pickDate(isStart: true),
              onClear: _startDate == null
                  ? null
                  : () => setState(() {
                        _startDate = null;
                        _dirty = true;
                      }),
            ),
            FormLayout.fieldGap,
            FormDateField(
              label: l10n.tripEndDateLabel,
              value: _endDate == null
                  ? l10n.commonOptional
                  : DateDisplay.format(_endDate!),
              helperText: l10n.tripEndDateHint,
              onPick: () => _pickDate(isStart: false),
              onClear: _endDate == null
                  ? null
                  : () => setState(() {
                        _endDate = null;
                        _dirty = true;
                      }),
            ),
            FormLayout.fieldGap,
            TextFormField(
              controller: _notesController,
              maxLines: 3,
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
