import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum CoverPhotoStatus {
  /// Foto obtida e convertida.
  picked,

  /// A pessoa fechou a câmera ou a galeria sem escolher.
  cancelled,

  /// Permissão da câmera negada (ainda pode ser pedida de novo).
  denied,

  /// Permissão negada permanentemente: só pelas Configurações do Android.
  permanentlyDenied,

  /// O aparelho não tem câmera disponível.
  unavailable,

  /// A imagem passou do limite de tamanho.
  tooLarge,

  /// Falha inesperada.
  error,
}

class CoverPhotoResult {
  final CoverPhotoStatus status;
  final String? base64;

  const CoverPhotoResult(this.status, [this.base64]);
}

/// Recurso nativo: câmera (com permissão em tempo de execução) e galeria
/// (seletor de fotos do sistema, que não exige permissão).
///
/// Privacidade: a imagem é reduzida (600x800, qualidade 60), limitada a
/// 400 KB e o arquivo temporário criado pela câmera é apagado depois da
/// leitura. Nenhum caminho de arquivo é registrado em log.
class CoverPhotoService {
  static const int maxBytes = 400 * 1024;

  late final ImagePicker _picker = ImagePicker();

  Future<CoverPhotoResult> fromCamera() async {
    try {
      final status = await Permission.camera.request();

      if (status.isPermanentlyDenied || status.isRestricted) {
        return const CoverPhotoResult(CoverPhotoStatus.permanentlyDenied);
      }

      if (!status.isGranted) {
        return const CoverPhotoResult(CoverPhotoStatus.denied);
      }
    } catch (_) {
      return const CoverPhotoResult(CoverPhotoStatus.error);
    }

    return _pick(ImageSource.camera);
  }

  Future<CoverPhotoResult> fromGallery() => _pick(ImageSource.gallery);

  Future<bool> openSettings() => openAppSettings();

  Future<CoverPhotoResult> _pick(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 800,
        imageQuality: 60,
      );

      if (picked == null) {
        return const CoverPhotoResult(CoverPhotoStatus.cancelled);
      }

      final bytes = await picked.readAsBytes();

      // A foto da câmera fica num arquivo temporário: apaga após a leitura.
      if (source == ImageSource.camera) {
        try {
          await File(picked.path).delete();
        } catch (_) {
          // Sem problema se o sistema já removeu o arquivo.
        }
      }

      if (bytes.length > maxBytes) {
        return const CoverPhotoResult(CoverPhotoStatus.tooLarge);
      }

      return CoverPhotoResult(CoverPhotoStatus.picked, base64Encode(bytes));
    } on PlatformException catch (e) {
      if (e.code == 'camera_access_denied') {
        return const CoverPhotoResult(CoverPhotoStatus.denied);
      }

      if (e.code == 'no_available_camera') {
        return const CoverPhotoResult(CoverPhotoStatus.unavailable);
      }

      return const CoverPhotoResult(CoverPhotoStatus.error);
    } catch (_) {
      return const CoverPhotoResult(CoverPhotoStatus.error);
    }
  }
}
