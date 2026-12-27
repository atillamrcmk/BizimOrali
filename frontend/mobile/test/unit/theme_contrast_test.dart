import 'dart:math';

import 'package:bizim_orali/app/theme/app_theme.dart';
import 'package:bizim_orali/app/theme/tokens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final l = [a.computeLuminance(), b.computeLuminance()];
  return (l.reduce(max) + 0.05) / (l.reduce(min) + 0.05);
}

/// Ekran görüntüsünden ölçüm kenar yumuşatmada yanıldığı için renkler doğrudan karşılaştırılır (WCAG AA).
void main() {
  for (final (name, theme) in [('açık', AppTheme.light), ('koyu', AppTheme.dark)]) {
    test('$name tema metin renkleri en az 4,5:1', () {
      final s = theme.colorScheme;
      final c = theme.extension<AppColors>()!;
      final pairs = {
        'metin': (s.onSurface, s.surface),
        'ikincil metin': (c.textSecondary, theme.scaffoldBackgroundColor),
        'birincil bağlantı': (s.primary, theme.scaffoldBackgroundColor),
        'birincil düğme': (s.onPrimary, s.primary),
        'seçili çip': (s.onSecondaryContainer, s.secondaryContainer),
        'açık durumu': (c.success, s.surface),
        'hata': (s.error, s.surface),
        'uyarı': (c.warning, c.warningSurface),
      };
      for (final MapEntry(:key, value: (fg, bg)) in pairs.entries) {
        expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: key);
      }
    });
  }
}
