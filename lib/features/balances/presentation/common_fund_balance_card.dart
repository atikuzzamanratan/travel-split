import 'package:flutter/material.dart';
import 'package:travelsplit/app/localization/generated/app_localizations.dart';
import 'package:travelsplit/features/balances/domain/balance_models.dart';

/// Clear common-fund member balance with formula rows and settlement result.
class CommonFundBalanceCard extends StatelessWidget {
  const CommonFundBalanceCard({
    super.key,
    required this.balance,
    required this.money,
    this.title,
    this.margin = const EdgeInsets.only(bottom: 8),
  });

  final ParticipantBalance balance;
  final String Function(int minor) money;
  final String? title;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final netLabel = balance.netMinor == 0
        ? l10n.balanceSettled
        : balance.netMinor > 0
        ? l10n.balanceShouldReceive(money(balance.netMinor))
        : l10n.balanceOwes(money(-balance.netMinor));

    return Card(
      margin: margin,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(
                title!,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              l10n.balanceSettlementLabel,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              netLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.commonFundBalanceExplain,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            _CalcRow(
              label: l10n.balanceDepositedLabel,
              value: money(balance.paidMinor),
            ),
            _CalcRow(
              label: '− ${l10n.balanceUnusedFundLabel}',
              value: money(balance.unusedFundCreditMinor),
              muted: true,
            ),
            _CalcRow(
              label: '− ${l10n.balanceExpenseShareLabel}',
              value: money(balance.shareMinor),
              muted: true,
            ),
            _CalcRow(
              label: '+ ${l10n.balanceSentLabel}',
              value: money(balance.settlementSentMinor),
              muted: true,
            ),
            _CalcRow(
              label: '− ${l10n.balanceReceivedLabel}',
              value: money(balance.settlementReceivedMinor),
              muted: true,
            ),
            const Divider(height: 20),
            _CalcRow(
              label: l10n.balanceSettlementLabel,
              value: netLabel,
              emphasize: true,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.commonFundBalanceFormula,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalcRow extends StatelessWidget {
  const _CalcRow({
    required this.label,
    required this.value,
    this.muted = false,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool muted;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      color: muted
          ? theme.colorScheme.onSurfaceVariant
          : theme.colorScheme.onSurface,
      fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
    );
    final valueStyle = emphasize
        ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)
        : theme.textTheme.bodyLarge;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}
