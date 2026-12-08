sealed class ApiException implements Exception {
  const ApiException();
}

class NoConnectionException extends ApiException {
  const NoConnectionException();
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

class NotFoundException extends ApiException {
  const NotFoundException();
}

class RequestException extends ApiException {
  const RequestException(this.statusCode);
  final int statusCode;
}

class ServerException extends ApiException {
  const ServerException(this.statusCode);
  final int statusCode;
}

class BadResponseException extends ApiException {
  const BadResponseException(this.message);
  final String message;
}
