import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? initialToken}) : _token = initialToken;

  final SecureStore _store;

  String? _token;
  bool _loading = false;
  String? _error;

  String? get token => _token;
  bool get signedIn => _token != null && _token!.isNotEmpty;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.trim().length < 4) {
      _error = 'Enter a valid email and a password of at least 4 characters.';
      notifyListeners();
      return false;
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final generatedToken =
          'lechu_${trimmedEmail.hashCode.abs()}_${DateTime.now().millisecondsSinceEpoch}';
      await _store.saveToken(generatedToken);
      _token = generatedToken;
      return true;
    } on Object {
      _error = 'Could not save session. Try again.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _token = null;
    _error = null;
    notifyListeners();
    await _store.clear();
  }

  Future<void> handleUnauthorized() async {
    if (!signedIn) return;
    _token = null;
    _error = 'Your session expired. Please sign in again.';
    notifyListeners();
    await _store.clear();
  }
}
