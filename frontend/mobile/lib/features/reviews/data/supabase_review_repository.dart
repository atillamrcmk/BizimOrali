import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure_mapper.dart';
import '../../../core/network/image_uploader.dart';
import '../../../core/services/image_service.dart';
import '../domain/review.dart';

class SupabaseReviewRepository implements ReviewRepository {
  SupabaseReviewRepository(this._client) : _uploader = ImageUploader(_client);
  final SupabaseClient _client;
  final ImageUploader _uploader;

  @override
  Future<List<Review>> list(
    String businessId, {
    ReviewSort sort = ReviewSort.newest,
    bool withPhotos = false,
    int offset = 0,
  }) => guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'get_business_reviews',
      params: {
        'p_business_id': businessId,
        'p_sort_by': sort.name,
        'p_with_photos': withPhotos,
        'p_limit': ReviewRepository.pageSize,
        'p_offset': offset,
      },
    );
    return rows.map((r) => _review((r as Map).cast<String, dynamic>())).toList();
  });

  Review _review(Map<String, dynamic> j) => Review(
    id: j['id'] as String,
    rating: j['rating'] as int,
    comment: j['comment'] as String?,
    createdAt: DateTime.parse(j['created_at'] as String),
    authorName: j['author_name'] as String,
    authorAvatarPath: j['author_avatar_path'] as String?,
    authorHometown: j['author_hometown'] as String?,
    images: [
      for (final i in j['images'] as List)
        ReviewImage(
          id: (i as Map)['id'] as String,
          storagePath: i['storage_path'] as String,
          isPending: i['moderation_status'] != 'approved',
        ),
    ],
    reply: j['reply_id'] == null
        ? null
        : ReviewReply(
            id: j['reply_id'] as String,
            content: j['reply_content'] as String,
            createdAt: DateTime.parse(j['reply_created_at'] as String),
          ),
    isMine: j['is_mine'] as bool,
  );

  @override
  Future<List<MyReview>> mine() => guard(() async {
    final rows = await _client.rpc<List<dynamic>>('get_my_reviews');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        MyReview(
          id: r['id'] as String,
          businessId: r['business_id'] as String,
          businessName: r['business_name'] as String,
          rating: r['rating'] as int,
          comment: r['comment'] as String?,
          isPublished: r['status'] == 'published',
          createdAt: DateTime.parse(r['created_at'] as String),
        ),
    ];
  });

  @override
  Future<String> save({required String businessId, String? reviewId, required int rating, String? comment}) =>
      guard(() async {
        final values = {'rating': rating, 'comment': (comment ?? '').trim().isEmpty ? null : comment!.trim()};
        final row = reviewId == null
            ? await _client.from('reviews').insert({'business_id': businessId, ...values}).select('id').single()
            : await _client.from('reviews').update(values).eq('id', reviewId).select('id').single();
        return row['id'] as String;
      });

  @override
  Future<void> delete(String reviewId) =>
      guard(() => _client.rpc<void>('delete_my_review', params: {'p_review_id': reviewId}));

  @override
  Future<void> addImage(String reviewId, ProcessedImage image) => _uploader.uploadReviewImage(reviewId, image);

  @override
  Future<void> saveReply({
    required String reviewId,
    required String businessId,
    String? replyId,
    required String content,
  }) => guard(() async {
    if (replyId == null) {
      await _client.from('review_replies').insert({
        'review_id': reviewId,
        'business_id': businessId,
        'content': content.trim(),
      });
    } else {
      await _client.from('review_replies').update({'content': content.trim()}).eq('id', replyId).select('id').single();
    }
  });
}
