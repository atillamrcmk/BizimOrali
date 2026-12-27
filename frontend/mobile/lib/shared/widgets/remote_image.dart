import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/config/app_config.dart';
import '../../core/network/supabase_providers.dart';
import '../design_system/category_style.dart';

enum ImageBucket {
  avatars('avatars', isPublic: true),
  businessImages('business-images', isPublic: false),
  reviewImages('review-images', isPublic: false);

  const ImageBucket(this.id, {required this.isPublic});
  final String id;
  final bool isPublic;
}

/// Storage görseli. Özel bucket'larda oturum başlığıyla `authenticated` ucuna gider:
/// adres sabit kaldığı için önbelleklenebilir, erişim kararını yine RLS verir.
class RemoteImage extends ConsumerWidget {
  const RemoteImage({
    super.key,
    required this.bucket,
    required this.path,
    required this.fallback,
    this.fit = BoxFit.cover,
    this.cacheWidth,
  });
  final ImageBucket bucket;
  final String? path;
  final Widget fallback;
  final BoxFit fit;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    if (path == null || config.isDemo) return fallback;
    final token = bucket.isPublic ? null : ref.watch(supabaseClientProvider).auth.currentSession?.accessToken;
    return CachedNetworkImage(
      imageUrl:
          '${config.supabaseUrl}/storage/v1/object/${bucket.isPublic ? 'public' : 'authenticated'}/${bucket.id}/$path',
      httpHeaders: {'apikey': config.supabasePublishableKey, if (token != null) 'Authorization': 'Bearer $token'},
      // Farklı hesabın görebildiği özel görsel, başka hesabın önbelleğinden okunmaz.
      cacheKey:
          '${bucket.id}/$path${token == null ? '' : '#${ref.watch(supabaseClientProvider).auth.currentUser?.id}'}',
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      memCacheWidth: cacheWidth,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}

/// Fotoğrafı olmayan işletme için kategoriye özgü çizim. Stok fotoğraf kullanılmaz;
/// gerçek bir fotoğrafmış izlenimi vermemesi bilinçli tercihtir.
class CategoryArt extends StatelessWidget {
  const CategoryArt({super.key, required this.icon, required this.color, this.iconSize = 34});
  final String icon;
  final String color;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final c = categoryColors(context, color);
    return CustomPaint(
      painter: _ArtPainter(c.background, c.foreground),
      child: Center(
        child: Icon(categoryIcon(icon), size: iconSize, color: c.foreground),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter(this.background, this.foreground);
  final Color background;
  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final paint = Paint()..color = foreground.withValues(alpha: 0.07);
    final hill = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.28, size.height * 0.5, size.width * 0.55, size.height * 0.74)
      ..quadraticBezierTo(size.width * 0.8, size.height * 0.92, size.width, size.height * 0.6)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(hill, paint)
      ..drawCircle(Offset(size.width * 0.84, size.height * 0.2), size.shortestSide * 0.13, paint);
  }

  @override
  bool shouldRepaint(_ArtPainter old) => old.background != background;
}
