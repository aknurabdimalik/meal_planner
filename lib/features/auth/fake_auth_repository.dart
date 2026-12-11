import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  static const username = 'demo';
  static const password = 'demo1234';

  @override
  Future<String> login(String username, String password) async {
    await Future<void>.delayed(delay);
    if (username == FakeAuthRepository.username &&
        password == FakeAuthRepository.password) {
      return 'fake-token';
    }
    throw const UnauthorizedException();
  }
}
