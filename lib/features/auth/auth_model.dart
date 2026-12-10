import 'package:flutter/foundation.dart';
import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this.store);
  final SecureStore store;
  bool signedIn = false;
  bool busy = false;
  String? error;

  Future<void> restore() async {
    signedIn = (await store.readToken()) != null;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    if (email.trim().isEmpty || password.length < 4) {
      error = 'Enter a valid email and password (4+ characters).';
      notifyListeners();
      return;
    }
    busy = true;
    error = null;
    notifyListeners();
    try {
      // Lab login is intentionally local; the API client owns token injection.
      await store.saveToken('travel-demo-token');
      signedIn = true;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await store.deleteToken();
    signedIn = false;
    notifyListeners();
  }
}
