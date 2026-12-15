import 'package:travelsplit/core/time/date_only.dart';
import 'package:travelsplit/features/trips/domain/funding_model.dart';

enum TripStatus { active, archived }

final class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.currencyMinorUnit,
    required this.status,
    required this.fundingModel,
    required this.createdAt,
    required this.updatedAt,
    this.destination,
    this.startDate,
    this.endDate,
    this.notes,
    this.coverImagePath,
  });

  final String id;
  final String name;
  final String? destination;
  final DateOnly? startDate;
  final DateOnly? endDate;
  final String currencyCode;
  final int currencyMinorUnit;
  final String? notes;
  final String? coverImagePath;
  final TripStatus status;
  final FundingModel fundingModel;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get usesCommonFund => fundingModel == FundingModel.commonFund;

  Trip copyWith({
    String? name,
    String? destination,
    DateOnly? startDate,
    DateOnly? endDate,
    String? currencyCode,
    int? currencyMinorUnit,
    String? notes,
    String? coverImagePath,
    bool clearCoverImagePath = false,
    TripStatus? status,
    DateTime? updatedAt,
  }) {
    return Trip(
      id: id,
      name: name ?? this.name,
      destination: destination ?? this.destination,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      currencyCode: currencyCode ?? this.currencyCode,
      currencyMinorUnit: currencyMinorUnit ?? this.currencyMinorUnit,
      notes: notes ?? this.notes,
      coverImagePath: clearCoverImagePath
          ? null
          : (coverImagePath ?? this.coverImagePath),
      status: status ?? this.status,
      fundingModel: fundingModel,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
