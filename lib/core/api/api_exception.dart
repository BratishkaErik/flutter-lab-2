sealed class ApiException implements Exception {
  const ApiException();

  String get userMessage => switch (this) {
    NoConnectionException() =>
      'No internet connection. Check your network and try again.',
    UnauthorizedException() => 'Your session has expired. Sign in again.',
    NotFoundException() => 'The requested item could not be found.',
    ClientErrorException(:final status) =>
      'Request could not be completed (HTTP $status).',
    ServerException(:final status) =>
      'Service is temporarily unavailable (HTTP $status).',
    BadResponseException() =>
      'Received an unexpected response from the server.',
  };
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

final class NotFoundException extends ApiException {
  const NotFoundException();
}

final class ClientErrorException extends ApiException {
  const ClientErrorException(this.status);
  final int status;
}

final class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

final class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);
  final String? detail;
}
