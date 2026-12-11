abstract interface class AuthRepository {
  /// Возвращает токен или бросает ApiException.
  Future<String> login(String username, String password);
}
