import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../errors/failure_mapper.dart';
import '../services/image_service.dart';

/// Yükleme sırası: dosya -> veritabanı satırı -> sunucu doğrulaması.
/// Satır eklenemezse dosya hemen silinir; istemci çökerse cleanup-orphans süpürür.
class ImageUploader {
  ImageUploader(this._client);
  final SupabaseClient _client;
  static const _uuid = Uuid();
  static const _timeout = Duration(seconds: 90);

  Future<void> uploadBusinessImage(String businessId, String kind, ProcessedImage image) => guard(() async {
    final id = _uuid.v4();
    final base = '$businessId/${_uuid.v4()}';
    await _withCleanup('business-images', {'$base.webp': image.full, '${base}_thumb.webp': image.thumbnail}, () async {
      await _client.from('business_images').insert({
        'id': id,
        'business_id': businessId,
        'kind': kind,
        'storage_path': '$base.webp',
        'thumbnail_path': '${base}_thumb.webp',
      });
    });
    await _client.functions.invoke('validate-image', body: {'source': 'business', 'image_id': id});
  }, timeout: _timeout);

  Future<void> uploadReviewImage(String reviewId, ProcessedImage image) => guard(() async {
    final id = _uuid.v4();
    final path = '$reviewId/${_uuid.v4()}.webp';
    await _withCleanup('review-images', {path: image.full}, () async {
      await _client.from('review_images').insert({'id': id, 'review_id': reviewId, 'storage_path': path});
    });
    await _client.functions.invoke('validate-image', body: {'source': 'review', 'image_id': id});
  }, timeout: _timeout);

  Future<String> uploadAvatar(String userId, ProcessedImage image) => guard(() async {
    final path = '$userId/${_uuid.v4()}.webp';
    await _upload('avatars', path, image.full);
    return path;
  }, timeout: _timeout);

  Future<void> removeAvatar(String path) => _client.storage.from('avatars').remove([path]);

  Future<void> _withCleanup(String bucket, Map<String, Uint8List> files, Future<void> Function() insertRow) async {
    try {
      for (final e in files.entries) {
        await _upload(bucket, e.key, e.value);
      }
      await insertRow();
    } catch (_) {
      await _client.storage.from(bucket).remove(files.keys.toList()).catchError((_) => <FileObject>[]);
      rethrow;
    }
  }

  Future<void> _upload(String bucket, String path, Uint8List bytes) => _client.storage
      .from(bucket)
      .uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/webp', cacheControl: '31536000'),
      );
}
