/// Path constants for [GoRouter].
abstract final class AppRoutes {
  static const trips = '/trips';
  static const tripNew = '/trips/new';
  static const tripsArchived = '/trips/archived';
  static const settings = '/settings';
  static const about = '/settings/about';
  static const privacy = '/settings/privacy';

  static String tripDetail(String tripId) => '/trips/$tripId';

  static String tripEdit(String tripId) => '/trips/$tripId/edit';

  static String tripSettings(String tripId) => '/trips/$tripId/settings';

  static String expenseNew(String tripId) => '/trips/$tripId/expenses/new';

  static String expenseEdit(String tripId, String expenseId) =>
      '/trips/$tripId/expenses/$expenseId/edit';

  static String fundDepositNew(String tripId) =>
      '/trips/$tripId/fund-deposits/new';

  static String fundDepositEdit(String tripId, String depositId) =>
      '/trips/$tripId/fund-deposits/$depositId/edit';

  static String participantDetail(String tripId, String participantId) =>
      '/trips/$tripId/people/$participantId';

  static String settlementNew(
    String tripId, {
    String? fromId,
    String? toId,
    int? amountMinor,
    String? currencyCode,
  }) {
    final params = <String, String>{};
    if (fromId != null) params['fromId'] = fromId;
    if (toId != null) params['toId'] = toId;
    if (amountMinor != null) params['amountMinor'] = '$amountMinor';
    if (currencyCode != null) params['currencyCode'] = currencyCode;
    if (params.isEmpty) {
      return '/trips/$tripId/settlements/new';
    }
    final query = params.entries
        .map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');
    return '/trips/$tripId/settlements/new?$query';
  }

  static String settlementEdit(String tripId, String settlementId) =>
      '/trips/$tripId/settlements/$settlementId/edit';
}
