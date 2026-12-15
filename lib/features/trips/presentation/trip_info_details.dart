import 'package:flutter/material.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/core/time/date_display.dart';
import 'package:travelsplit/features/trips/domain/trip.dart';

/// Which fields [TripInfoDetails] should show.
enum TripInfoVariant {
  /// Home / archived cards: place, dates, days, members, currency, funding.
  home,

  /// Trip detail header: place + dates with day count in brackets only.
  detail,
}

/// Labeled trip meta rows shared by home cards and trip detail header.
class TripInfoDetails extends StatelessWidget {
  const TripInfoDetails({
    super.key,
    required this.trip,
    required this.currencyMarks,
    this.dense = false,
    this.variant = TripInfoVariant.home,
    this.memberCount,
  });

  final Trip trip;
  final String currencyMarks;
  final bool dense;
  final TripInfoVariant variant;

  /// Home cards only — total people on the trip.
  final int? memberCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final destination = trip.destination?.trim();
    final gap = dense ? 6.0 : 8.0;
    final isDetail = variant == TripInfoVariant.detail;

    final dateValue = isDetail
        ? DateDisplay.rangeWithDayCount(
            trip.startDate,
            trip.endDate,
            daysLabel: (days) => l10n.tripCardDaysCount('$days'),
          )
        : DateDisplay.range(trip.startDate, trip.endDate);
    final totalDays = DateDisplay.inclusiveDays(trip.startDate, trip.endDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (destination != null && destination.isNotEmpty)
          TripLabeledLine(
            label: l10n.tripCardPlaceLabel,
            value: destination,
          ),
        if (dateValue != null) ...[
          SizedBox(height: gap),
          TripLabeledLine(
            label: l10n.tripCardDatesLabel,
            value: dateValue,
          ),
        ],
        if (!isDetail) ...[
          if (totalDays != null) ...[
            SizedBox(height: gap),
            Text(
              l10n.tripCardTotalDays('$totalDays'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (memberCount != null) ...[
            SizedBox(height: gap),
            TripLabeledLine(
              label: l10n.tripCardMembersLabel,
              value: '$memberCount',
            ),
          ],
          SizedBox(height: gap),
          TripLabeledLine(
            label: l10n.tripCardCurrencyLabel,
            value: currencyMarks,
          ),
          SizedBox(height: gap),
          TripLabeledLine(
            label: l10n.tripCardFundingLabel,
            value: trip.usesCommonFund
                ? l10n.fundingModelCommonFund
                : l10n.fundingModelPayAsYouGo,
          ),
        ],
      ],
    );
  }
}

class TripLabeledLine extends StatelessWidget {
  const TripLabeledLine({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RichText(
      text: TextSpan(
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
        children: [
          TextSpan(
            text: '$label: ',
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}
