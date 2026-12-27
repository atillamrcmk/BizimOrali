import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_mapper.dart';
import '../domain/report.dart';

class SupabaseReportRepository implements ReportRepository {
  SupabaseReportRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<void> submit(ReportTarget target, ReportReason reason, String? description) async {
    try {
      await guard(
        () => _client.from('reports').insert({
          'business_id': target.businessId,
          'review_id': target.reviewId,
          'reason': reason.code,
          'description': (description ?? '').trim().isEmpty ? null : description!.trim(),
        }),
      );
    } on ConflictFailure {
      throw const ValidationFailure('Bu konuda açık bir bildirimin zaten var.');
    }
  }
}
