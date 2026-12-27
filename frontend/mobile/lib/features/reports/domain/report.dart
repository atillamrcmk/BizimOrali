enum ReportReason {
  fakeBusiness('fake_business', 'Sahte işletme'),
  wrongLocation('wrong_location', 'Yanlış konum'),
  wrongContact('wrong_contact', 'Yanlış iletişim bilgisi'),
  inappropriate('inappropriate', 'Uygunsuz içerik'),
  fakeReview('fake_review', 'Sahte yorum'),
  spam('spam', 'Spam'),
  other('other', 'Diğer');

  const ReportReason(this.code, this.label);
  final String code;
  final String label;

  static const forBusiness = [fakeBusiness, wrongLocation, wrongContact, inappropriate, spam, other];
  static const forReview = [fakeReview, inappropriate, spam, other];
}

/// Şikâyet tek bir hedefe bağlanır; bu yüzden iki ayrı kurucu vardır.
class ReportTarget {
  const ReportTarget.business(String this.businessId) : reviewId = null;
  const ReportTarget.review(String this.reviewId) : businessId = null;
  final String? businessId;
  final String? reviewId;
}

abstract interface class ReportRepository {
  Future<void> submit(ReportTarget target, ReportReason reason, String? description);
}
