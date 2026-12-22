import 'package:flutter_test/flutter_test.dart';
import 'package:meu_primeiro_app/viewmodels/auth_viewmodel.dart';

import 'support/fakes.dart';

void main() {
  group('AuthViewModel', () {
    late FakeAuthRepository repository;
    late AuthViewModel viewModel;

    setUp(() {
      repository = FakeAuthRepository();
      viewModel = AuthViewModel(repository: repository);
    });

    tearDown(() => viewModel.dispose());

    test('valida campos vazios sem chamar o serviço', () async {
      final ok = await viewModel.login('', '');

      expect(ok, isFalse);
      expect(viewModel.errorMessage, 'Preencha todos os campos.');
      expect(repository.currentUser, isNull);
    });

    test('valida formato do e-mail', () async {
      final ok = await viewModel.login('email-invalido', 'senha123');

      expect(ok, isFalse);
      expect(viewModel.errorMessage, 'Digite um e-mail válido.');
    });

    test('login com sucesso abre a sessão e encerra o loading', () async {
      final states = <bool>[];
      viewModel.addListener(() => states.add(viewModel.loading));

      final ok = await viewModel.login('leitor@example.com', 'senha123');

      expect(ok, isTrue);
      expect(viewModel.currentUser?.uid, 'uid-teste');
      expect(viewModel.errorMessage, isNull);
      expect(states, [true, false]);
    });

    test('login com senha errada informa erro genérico', () async {
      final ok = await viewModel.login('leitor@example.com', 'errada');

      expect(ok, isFalse);
      expect(viewModel.errorMessage, 'Não foi possível realizar o login.');
      expect(viewModel.loading, isFalse);
    });

    test('cadastro exige senha com pelo menos 6 caracteres', () async {
      final ok = await viewModel.register('Ana', 'ana@example.com', '123');

      expect(ok, isFalse);
      expect(
        viewModel.errorMessage,
        'A senha deve ter pelo menos 6 caracteres.',
      );
    });

    test('cadastro grava o nome do usuário', () async {
      final ok = await viewModel.register('Ana', 'ana@example.com', 'senha123');

      expect(ok, isTrue);
      expect(viewModel.currentUser?.displayName, 'Ana');
    });

    test('logout encerra a sessão e limpa o cache local', () async {
      await viewModel.login('leitor@example.com', 'senha123');
      await viewModel.logout();

      expect(viewModel.currentUser, isNull);
      expect(repository.cacheCleared, isTrue);
    });

    test('mesma mensagem para e-mail inexistente e senha errada', () {
      expect(
        AuthViewModel.messageForCode('user-not-found'),
        AuthViewModel.messageForCode('wrong-password'),
      );
      expect(
        AuthViewModel.messageForCode('invalid-credential'),
        'E-mail ou senha incorretos.',
      );
    });
  });
}
