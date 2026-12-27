/// Uygulamanın tek hata dili. Data katmanı tüm istisnaları buna çevirir;
/// arayüz yalnızca [message] gösterir, teknik ayrıntı [debugInfo] içinde kalır.
sealed class Failure implements Exception {
  const Failure(this.message, {this.debugInfo});
  final String message;
  final String? debugInfo;

  @override
  String toString() => '$runtimeType(${debugInfo ?? message})';
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.debugInfo}) : super('İnternet bağlantını kontrol et.');
}

final class AuthenticationFailure extends Failure {
  const AuthenticationFailure([super.message = 'Oturumun sona erdi. Yeniden giriş yap.', String? debug])
    : super(debugInfo: debug);
}

final class AuthorizationFailure extends Failure {
  const AuthorizationFailure({super.debugInfo}) : super('Bu işlem için yetkin yok.');
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.debugInfo});
}

final class ConflictFailure extends Failure {
  const ConflictFailure([super.message = 'Bu kayıt başka bir yerde değişti. Sayfayı yenileyip tekrar dene.']);
}

final class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Fotoğraf yüklenemedi. Lütfen tekrar dene.', String? debug])
    : super(debugInfo: debug);
}

final class LocationFailure extends Failure {
  const LocationFailure([super.message = 'Konum izni verilmedi. Şehir seçerek devam edebilirsin.']);
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure() : super('Çok fazla deneme yaptın. Biraz sonra tekrar dene.');
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Bu işletme şu anda görüntülenemiyor.']);
}

final class ServerFailure extends Failure {
  const ServerFailure({super.debugInfo}) : super('Sunucuda bir sorun oluştu. Lütfen tekrar dene.');
}

final class UnknownFailure extends Failure {
  const UnknownFailure({super.debugInfo}) : super('Beklenmeyen bir sorun oluştu. Lütfen tekrar dene.');
}

String failureMessage(Object error) => error is Failure ? error.message : const UnknownFailure().message;
