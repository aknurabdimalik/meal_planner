import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<String> login(String username, String password) async {
    try {
      final json = await _api.post('/auth/login', {
        'username': username,
        'password': password,
        'expiresInMins': 60,
      });
      if (json case {'accessToken': final String token}) return token;
      throw const BadResponseException('auth: no accessToken');
    } on RequestException catch (error) {
      if (error.statusCode == 400) throw const UnauthorizedException();
      rethrow;
    }
  }
}
