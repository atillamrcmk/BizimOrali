import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_mapper.dart';
import '../../../core/network/image_uploader.dart';
import '../../../core/services/image_service.dart';
import '../domain/profile.dart';

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);
  final SupabaseClient _client;
  static const _columns =
      'id, display_name, avatar_path, hometown_city_id, hometown_district_id, '
      'residence_city_id, residence_district_id, bio, show_hometown';

  String get _userId => _client.auth.currentUser?.id ?? (throw const AuthenticationFailure());

  Profile _map(Map<String, dynamic> j) => Profile(
    id: j['id'] as String,
    displayName: j['display_name'] as String,
    avatarPath: j['avatar_path'] as String?,
    hometownCityId: j['hometown_city_id'] as int?,
    hometownDistrictId: j['hometown_district_id'] as int?,
    residenceCityId: j['residence_city_id'] as int?,
    residenceDistrictId: j['residence_district_id'] as int?,
    bio: j['bio'] as String?,
    showHometown: j['show_hometown'] as bool,
  );

  @override
  Future<Profile> get() =>
      guard(() async => _map(await _client.from('profiles').select(_columns).eq('id', _userId).single()));

  @override
  Future<Profile> update(Profile p) => guard(
    () async => _map(
      await _client
          .from('profiles')
          .update({
            'display_name': p.displayName.trim(),
            'hometown_city_id': p.hometownCityId,
            'hometown_district_id': p.hometownDistrictId,
            'residence_city_id': p.residenceCityId,
            'residence_district_id': p.residenceDistrictId,
            'bio': (p.bio ?? '').trim().isEmpty ? null : p.bio!.trim(),
            'show_hometown': p.showHometown,
          })
          .eq('id', _userId)
          .select(_columns)
          .single(),
    ),
  );

  @override
  Future<Profile> changeAvatar(Profile profile, ProcessedImage image) async {
    final uploader = ImageUploader(_client);
    final path = await uploader.uploadAvatar(_userId, image);
    final updated = await guard(
      () async => _map(
        await _client.from('profiles').update({'avatar_path': path}).eq('id', _userId).select(_columns).single(),
      ),
    );
    if (profile.avatarPath case final old?) {
      await uploader.removeAvatar(old).catchError((_) {});
    }
    return updated;
  }
}
