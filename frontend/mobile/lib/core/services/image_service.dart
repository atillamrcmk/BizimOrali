import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../errors/failure.dart';

enum ImagePreset {
  avatar(256, 256),
  cover(1280, 960),
  gallery(1600, 1600);

  const ImagePreset(this.maxWidth, this.maxHeight);
  final int maxWidth;
  final int maxHeight;
}

class ProcessedImage {
  const ProcessedImage(this.full, this.thumbnail);
  final Uint8List full;
  final Uint8List thumbnail;
}

/// Seçilen fotoğrafı cihazda küçültüp WebP'ye çevirir. `keepExif: false` konum dahil
/// tüm EXIF bilgisini atar; sunucudaki validate-image bunu ayrıca denetler.
class ImageService {
  const ImageService();
  static const _maxBytes = 2 * 1024 * 1024;

  Future<ProcessedImage?> pick(ImagePreset preset, {ImageSource source = ImageSource.gallery}) async {
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(source: source, maxWidth: 2400, maxHeight: 2400, requestFullMetadata: false);
    } catch (_) {
      throw const StorageFailure('Fotoğrafa erişilemedi. İzinleri kontrol et.');
    }
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final full = await _compress(bytes, preset.maxWidth, preset.maxHeight, 80);
    if (full.length > _maxBytes) throw const StorageFailure('Fotoğraf çok büyük. Başka bir fotoğraf dene.');
    return ProcessedImage(full, await _compress(bytes, 400, 400, 72));
  }

  Future<Uint8List> _compress(Uint8List bytes, int maxWidth, int maxHeight, int quality) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final info = await ui.ImageDescriptor.encoded(buffer);
      final scale = [maxWidth / info.width, maxHeight / info.height, 1.0].reduce((a, b) => a < b ? a : b);
      return await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: (info.width * scale).round(),
        minHeight: (info.height * scale).round(),
        quality: quality,
        format: CompressFormat.webp,
        keepExif: false,
      );
    } catch (_) {
      throw const StorageFailure('Bu dosya bir fotoğraf olarak açılamadı.');
    }
  }
}

final imageServiceProvider = Provider<ImageService>((ref) => const ImageService());
