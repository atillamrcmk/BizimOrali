import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 26});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'BizimOralı',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/images/logo_mark.png', height: size * 1.25, cacheHeight: 160),
        SizedBox(width: size * 0.22),
        Text(
          'BizimOralı',
          style: context.text.headlineSmall?.copyWith(fontSize: size * 0.86, color: context.scheme.primary),
        ),
      ],
    ),
  );
}
