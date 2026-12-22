import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _repository;

  AuthViewModel({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool loading = false;
  String? errorMessage;

  AppUser? get currentUser => _repository.currentUser;

  Stream<AppUser?> get authStateChanges => _repository.authStateChanges;

  Future<bool> login(String email, String password) async {
    final validation = _validate(email: email, password: password);

    if (validation != null) {
      errorMessage = validation;
      notifyListeners();
      return false;
    }

    return _run(
      () => _repository.login(email.trim(), password),
      'Não foi possível realizar o login.',
    );
  }

  Future<bool> register(String name, String email, String password) async {
    final validation = name.trim().isEmpty
        ? 'Preencha todos os campos.'
        : _validate(email: email, password: password, checkLength: true);

    if (validation != null) {
      errorMessage = validation;
      notifyListeners();
      return false;
    }

    return _run(
      () => _repository.register(name.trim(), email.trim(), password),
      'Não foi possível realizar o cadastro.',
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    notifyListeners();
  }

  String? _validate({
    required String email,
    required String password,
    bool checkLength = false,
  }) {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Preencha todos os campos.';
    }

    if (!_emailPattern.hasMatch(email.trim())) {
      return 'Digite um e-mail válido.';
    }

    if (checkLength && password.length < 6) {
      return 'A senha deve ter pelo menos 6 caracteres.';
    }

    return null;
  }

  Future<bool> _run(
    Future<AppUser?> Function() action,
    String fallbackMessage,
  ) async {
    loading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = messageForCode(e.code);
      return false;
    } catch (_) {
      errorMessage = fallbackMessage;
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Traduz os códigos do Firebase. Senha errada e e-mail inexistente
  /// recebem a mesma mensagem para não revelar quem tem conta.
  static String messageForCode(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'invalid-email':
        return 'Digite um e-mail válido.';
      case 'weak-password':
        return 'A senha deve ter pelo menos 6 caracteres.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde e tente novamente.';
      case 'network-request-failed':
        return 'Verifique sua conexão com a internet.';
      default:
        return 'Ocorreu um erro. Tente novamente.';
    }
  }
}
