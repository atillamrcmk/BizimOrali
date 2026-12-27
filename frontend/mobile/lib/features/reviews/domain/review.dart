import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/services/image_service.dart';

part 'review.freezed.dart';

@freezed
abstract class Review with _$Review {
  const factory Review({
    required String id,
    required int rating,
    String? comment,
    required DateTime createdAt,
    required String authorName,
    String? authorAvatarPath,

    /// Yalnızca kullanıcı paylaşmayı seçtiyse dolu gelir.
    String? authorHometown,
    @Default([]) List<ReviewImage> images,
    ReviewReply? reply,
    @Default(false) bool isMine,
  }) = _Review;
}

@freezed
abstract class ReviewImage with _$ReviewImage {
  const factory ReviewImage({required String id, required String storagePath, @Default(false) bool isPending}) =
      _ReviewImage;
}

@freezed
abstract class ReviewReply with _$ReviewReply {
  const factory ReviewReply({required String id, required String content, required DateTime createdAt}) = _ReviewReply;
}

@freezed
abstract class MyReview with _$MyReview {
  const factory MyReview({
    required String id,
    required String businessId,
    required String businessName,
    required int rating,
    String? comment,
    required bool isPublished,
    required DateTime createdAt,
  }) = _MyReview;
}

enum ReviewSort {
  newest('En yeni'),
  highest('En yüksek puan'),
  lowest('En düşük puan');

  const ReviewSort(this.label);
  final String label;
}

abstract interface class ReviewRepository {
  static const pageSize = 20;
  static const maxImages = 3;

  Future<List<Review>> list(
    String businessId, {
    ReviewSort sort = ReviewSort.newest,
    bool withPhotos = false,
    int offset = 0,
  });
  Future<List<MyReview>> mine();

  /// [reviewId] verilirse günceller, verilmezse oluşturur. Yorumun kimliğini döner.
  Future<String> save({required String businessId, String? reviewId, required int rating, String? comment});
  Future<void> delete(String reviewId);
  Future<void> addImage(String reviewId, ProcessedImage image);
  Future<void> saveReply({
    required String reviewId,
    required String businessId,
    String? replyId,
    required String content,
  });
}
