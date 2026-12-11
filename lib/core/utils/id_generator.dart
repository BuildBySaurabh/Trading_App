/// Unique-enough ids for local records.
abstract final class IdGenerator {
  static int _sequence = 0;

  static String next(String prefix) {
    _sequence++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_sequence';
  }
}
