import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository, this._store, {required this._signedIn});

  final AuthRepository _repository;
  final SecureStore _store;

  bool _signedIn;
  bool get signedIn => _signedIn;

  Future<ApiException?> signIn(String username, String password) async {
    try {
      final token = await _repository.login(username, password);
      await _store.writeToken(token);
      _signedIn = true;
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      return error;
    }
  }

  Future<void> signOut() async {
    await _store.deleteToken();
    _signedIn = false;
    notifyListeners();
  }

  Future<void> expire() async {
    if (!_signedIn) return;
    await signOut();
  }
}
