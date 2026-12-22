// ignore_for_file: prefer_initializing_formals

import 'package:material_ui/material_ui.dart';

import '../services/cover_photo_service.dart';

/// Estado da escolha de capa no formulário do livro.
class CoverPickerViewModel extends ChangeNotifier {
  final CoverPhotoService _service;

  CoverPickerViewModel({required CoverPhotoService service, String? initial})
    : _service = service,
      coverBase64 = initial;

  String? coverBase64;
  bool busy = false;

  /// Mensagem para a pessoa (negação, alternativa, erro).
  String? message;

  /// Verdadeiro quando só as Configurações do Android liberam a câmera.
  bool showSettingsShortcut = false;

  Future<void> takePhoto() => _run(_service.fromCamera);

  Future<void> pickFromGallery() => _run(_service.fromGallery);

  Future<void> openSettings() async {
    await _service.openSettings();
  }

  void removeCover() {
    coverBase64 = null;
    message = null;
    showSettingsShortcut = false;
    notifyListeners();
  }

  Future<void> _run(Future<CoverPhotoResult> Function() action) async {
    busy = true;
    message = null;
    showSettingsShortcut = false;
    notifyListeners();

    final result = await action();

    switch (result.status) {
      case CoverPhotoStatus.picked:
        coverBase64 = result.base64;
      case CoverPhotoStatus.cancelled:
        // Nada muda: a capa anterior é mantida.
        break;
      case CoverPhotoStatus.denied:
        message =
            'Permissão da câmera negada. Você pode escolher a capa '
            'pela galeria ou salvar o livro sem capa.';
      case CoverPhotoStatus.permanentlyDenied:
        message =
            'A câmera está bloqueada para este app. Libere em '
            'Configurações ou use a galeria.';
        showSettingsShortcut = true;
      case CoverPhotoStatus.unavailable:
        message = 'Câmera indisponível neste aparelho. Use a galeria.';
      case CoverPhotoStatus.tooLarge:
        message = 'Imagem muito grande. Escolha uma imagem menor.';
      case CoverPhotoStatus.error:
        message = 'Não foi possível obter a imagem. Tente novamente.';
    }

    busy = false;
    notifyListeners();
  }
}
