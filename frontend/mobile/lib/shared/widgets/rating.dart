import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../core/utils/formatters.dart';

class RatingLabel extends StatelessWidget {
  const RatingLabel({super.key, required this.average, required this.count, this.showWord = false});
  final double average;
  final int count;
  final bool showWord;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return Text('Henüz yorum yok', style: context.text.bodySmall);
    return Semantics(
      label: '5 üzerinden ${formatRating(average)} puan, $count yorum',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 18, color: context.colors.star),
          const SizedBox(width: 3),
          Text(formatRating(average), style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(width: 4),
          Text('($count${showWord ? ' yorum' : ''})', style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class Stars extends StatelessWidget {
  const Stars({super.key, required this.value, this.size = 18});
  final double value;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '5 üzerinden ${formatRating(value)} yıldız',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            value >= i - 0.25
                ? Icons.star_rounded
                : value >= i - 0.75
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded,
            size: size,
            color: context.colors.star,
          ),
      ],
    ),
  );
}

class StarPicker extends StatelessWidget {
  const StarPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 1; i <= 5; i++)
        IconButton(
          key: Key('star_$i'),
          onPressed: () => onChanged(i),
          tooltip: '$i yıldız',
          iconSize: 40,
          padding: const EdgeInsets.all(6),
          icon: Icon(i <= value ? Icons.star_rounded : Icons.star_outline_rounded, color: context.colors.star),
        ),
    ],
  );
}
