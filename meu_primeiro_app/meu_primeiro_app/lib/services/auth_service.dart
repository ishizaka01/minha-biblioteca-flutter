import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

/// Comunicação direta com o Firebase Authentication.
class AuthService {
  // Inicialização sob demanda: só acessa o Firebase quando for usado.
  late final FirebaseAuth _auth = FirebaseAuth.instance;

  AppUser? _toAppUser(User? user) {
    if (user == null) return null;

    return AppUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }

  Future<AppUser?> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    return _toAppUser(credential.user);
  }

  Future<AppUser?> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await credential.user?.updateDisplayName(name);
    await credential.user?.reload();

    return _toAppUser(_auth.currentUser);
  }

  Future<void> logout() {
    return _auth.signOut();
  }

  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  Stream<AppUser?> get authStateChanges =>
      _auth.authStateChanges().map(_toAppUser);
}
