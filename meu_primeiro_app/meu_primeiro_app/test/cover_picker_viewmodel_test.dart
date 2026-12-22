import 'package:flutter_test/flutter_test.dart';
import 'package:meu_primeiro_app/services/cover_photo_service.dart';
import 'package:meu_primeiro_app/viewmodels/cover_picker_viewmodel.dart';

import 'support/fakes.dart';

void main() {
  group('CoverPickerViewModel (recurso nativo)', () {
    late FakeCoverPhotoService service;
    late CoverPickerViewModel viewModel;

    setUp(() {
      service = FakeCoverPhotoService();
      viewModel = CoverPickerViewModel(service: service);
    });

    tearDown(() => viewModel.dispose());

    test('câmera permitida guarda a foto', () async {
      service.cameraResult = const CoverPhotoResult(
        CoverPhotoStatus.picked,
        'abc',
      );

      await viewModel.takePhoto();

      expect(viewModel.coverBase64, 'abc');
      expect(viewModel.message, isNull);
      expect(viewModel.busy, isFalse);
    });

    test('permissão negada sugere a galeria e não muda a capa', () async {
      await viewModel.takePhoto();

      expect(viewModel.coverBase64, isNull);
      expect(viewModel.message, contains('galeria'));
      expect(viewModel.showSettingsShortcut, isFalse);
    });

    test('negada permanentemente mostra atalho das Configurações', () async {
      service.cameraResult = const CoverPhotoResult(
        CoverPhotoStatus.permanentlyDenied,
      );

      await viewModel.takePhoto();

      expect(viewModel.showSettingsShortcut, isTrue);

      await viewModel.openSettings();
      expect(service.settingsOpened, 1);
    });

    test('cancelar mantém a capa anterior', () async {
      final vm = CoverPickerViewModel(service: service, initial: 'antiga');
      service.cameraResult = const CoverPhotoResult(CoverPhotoStatus.cancelled);

      await vm.takePhoto();

      expect(vm.coverBase64, 'antiga');
      expect(vm.message, isNull);
      vm.dispose();
    });

    test('câmera indisponível orienta usar a galeria', () async {
      service.cameraResult = const CoverPhotoResult(
        CoverPhotoStatus.unavailable,
      );

      await viewModel.takePhoto();

      expect(viewModel.message, contains('galeria'));
    });

    test('galeria (alternativa sem permissão) e remoção da capa', () async {
      await viewModel.pickFromGallery();
      expect(viewModel.coverBase64, isNotNull);

      viewModel.removeCover();
      expect(viewModel.coverBase64, isNull);
    });

    test('imagem grande é recusada', () async {
      service.galleryResult = const CoverPhotoResult(CoverPhotoStatus.tooLarge);

      await viewModel.pickFromGallery();

      expect(viewModel.coverBase64, isNull);
      expect(viewModel.message, contains('muito grande'));
    });
  });
}
