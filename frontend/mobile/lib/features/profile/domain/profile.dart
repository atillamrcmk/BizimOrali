import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/services/image_service.dart';

part 'profile.freezed.dart';

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    required String displayName,
    String? avatarPath,
    int? hometownCityId,
    int? hometownDistrictId,
    int? residenceCityId,
    int? residenceDistrictId,
    String? bio,
    @Default(false) bool showHometown,
  }) = _Profile;
}

abstract interface class ProfileRepository {
  Future<Profile> get();
  Future<Profile> update(Profile profile);
  Future<Profile> changeAvatar(Profile profile, ProcessedImage image);
}
