import 'package:uuid/uuid.dart';

/// Stable UUID v4 identifiers for persisted entities.
final class IdGenerator {
  const IdGenerator([this._uuid = const Uuid()]);

  final Uuid _uuid;

  String next() => _uuid.v4();
}
