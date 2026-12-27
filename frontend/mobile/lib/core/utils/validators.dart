/// İstemci doğrulaması yalnızca hızlı geri bildirim içindir; asıl kural veritabanı kısıtlarındadır.
abstract final class Validators {
  static String? required(String? v, {int min = 2, String label = 'Bu alan'}) =>
      (v ?? '').trim().length < min ? '$label en az $min karakter olmalı.' : null;

  static String? email(String? v) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch((v ?? '').trim()) ? null : 'Geçerli bir e-posta gir.';

  static String? password(String? v) {
    final p = v ?? '';
    if (p.length < 8 || !RegExp('[A-Za-z]').hasMatch(p) || !RegExp('[0-9]').hasMatch(p)) {
      return 'En az 8 karakter, harf ve rakam kullan.';
    }
    return null;
  }

  static String? phone(String? v) => normalizePhone(v) == null ? 'Geçerli bir telefon gir (05xx xxx xx xx).' : null;
  static String? optionalPhone(String? v) => (v ?? '').trim().isEmpty ? null : phone(v);

  static String? optionalWebsite(String? v) {
    if ((v ?? '').trim().isEmpty) return null;
    final uri = Uri.tryParse(normalizeWebsite(v!));
    return uri != null && uri.host.contains('.') && !uri.host.contains(' ') ? null : 'Geçerli bir internet adresi gir.';
  }

  static String? optionalInstagram(String? v) {
    final name = (v ?? '').trim().replaceFirst('@', '');
    return name.isEmpty || RegExp(r'^[A-Za-z0-9._]{1,30}$').hasMatch(name) ? null : 'Yalnızca kullanıcı adını yaz.';
  }
}

/// Yaygın Türkiye yazımlarını E.164 biçimine çevirir; geçersizse null.
String? normalizePhone(String? input) {
  final raw = (input ?? '').replaceAll(RegExp(r'[\s()\-.]'), '');
  final value = raw.startsWith('+')
      ? raw
      : raw.startsWith('00')
      ? '+${raw.substring(2)}'
      : raw.startsWith('0')
      ? '+90${raw.substring(1)}'
      : raw.length == 10
      ? '+90$raw'
      : '+$raw';
  if (!RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(value)) return null;
  if (value.startsWith('+90') && value.length != 13) return null;
  return value;
}

String normalizeWebsite(String input) {
  final v = input.trim();
  return v.toLowerCase().startsWith('http://') || v.toLowerCase().startsWith('https://') ? v : 'https://$v';
}
