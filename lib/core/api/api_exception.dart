sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No internet connection']);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Please sign in again']);
}

final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'The requested item was not found']);
}

final class ValidationException extends ApiException {
  const ValidationException([super.message = 'The server rejected the data']);
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode, [String message = 'Server error'])
      : super(message);
  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(
      [super.message = 'The server returned invalid data']);
}
