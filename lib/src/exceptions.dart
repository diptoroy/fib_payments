class FibApiException implements Exception {
  final String message;
  FibApiException(this.message);

  @override
  String toString() => 'FibApiException: $message';
}

class FibAuthException implements Exception {
  final String message;
  FibAuthException(this.message);

  @override
  String toString() => 'FibAuthException: $message';
}
