import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Memleket kartının özgün çizimi. Bayburt için kale ve Çoruh, diğer iller için genel bir
/// Anadolu kasabası. Yeni il eklemek için [_landmarks] eşlemesine bir çizer eklemek yeterlidir.
class HometownArt extends StatelessWidget {
  const HometownArt({super.key, this.cityId});
  final int? cityId;

  static final _landmarks = <int, void Function(Canvas, Size)>{69: _paintBayburt};

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.infinite, painter: _ScenePainter(_landmarks[cityId] ?? _paintTown)),
  );
}

const _far = Color(0xFF2E8B73), _mid = Color(0xFF1F7A62), _near = Color(0xFF0B5A47);
const _stone = Color(0xFFF3E6CF), _stoneShade = Color(0xFFDCC9A6), _roof = Color(0xFFE58A3C), _sun = Color(0xFFFFC27A);

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.foreground);
  final void Function(Canvas, Size) foreground;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.26), size.height * 0.12, Paint()..color = _sun);
    _hill(canvas, size, _far, [0.72, 0.5, 0.6, 0.38, 0.62]);
    foreground(canvas, size);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.foreground != foreground;
}

void _hill(Canvas canvas, Size s, Color color, List<double> heights) {
  final path = Path()..moveTo(0, s.height);
  final step = s.width / (heights.length - 1);
  path.lineTo(0, s.height * heights.first);
  for (var i = 1; i < heights.length; i++) {
    final x = step * i, y = s.height * heights[i];
    path.cubicTo(x - step / 2, s.height * heights[i - 1], x - step / 2, y, x, y);
  }
  path
    ..lineTo(s.width, s.height)
    ..close();
  canvas.drawPath(path, Paint()..color = color);
}

void _paintBayburt(Canvas canvas, Size s) {
  _hill(canvas, s, _mid, [0.95, 0.72, 0.5, 0.52, 0.86]);
  final stone = Paint()..color = _stone, shade = Paint()..color = _stoneShade;
  // Surlar: tepenin üstünde basamaklı ilerler, burçlarla kesilir.
  void wall(double x, double y, double w, double h, {bool tower = false}) {
    final r = Rect.fromLTWH(s.width * x, s.height * y, s.width * w, s.height * h);
    canvas.drawRect(r, stone);
    canvas.drawRect(Rect.fromLTWH(r.left, r.top, r.width * (tower ? 0.28 : 1), tower ? r.height : 2), shade);
    final n = max(2, (r.width / 7).round());
    final step = r.width / (n * 2 - 1);
    for (var i = 0; i < n; i++) {
      canvas.drawRect(Rect.fromLTWH(r.left + step * 2 * i, r.top - 4, step, 4.5), stone);
    }
  }

  wall(0.30, 0.50, 0.17, 0.17);
  wall(0.45, 0.41, 0.22, 0.17);
  wall(0.66, 0.46, 0.17, 0.17);
  wall(0.27, 0.42, 0.065, 0.28, tower: true);
  wall(0.435, 0.32, 0.07, 0.30, tower: true);
  wall(0.625, 0.35, 0.07, 0.27, tower: true);
  wall(0.80, 0.44, 0.065, 0.26, tower: true);
  final gate = Rect.fromCenter(
    center: Offset(s.width * 0.565, s.height * 0.525),
    width: s.width * 0.045,
    height: s.height * 0.11,
  );
  canvas.drawRRect(
    RRect.fromRectAndCorners(gate, topLeft: const Radius.circular(20), topRight: const Radius.circular(20)),
    Paint()..color = _near,
  );
  _hill(canvas, s, _near, [0.82, 0.78, 0.66, 0.68, 0.8]);
  // Çoruh nehri
  final river = Path()
    ..moveTo(s.width * 0.1, s.height)
    ..cubicTo(s.width * 0.35, s.height * 0.84, s.width * 0.6, s.height * 0.99, s.width, s.height * 0.86)
    ..lineTo(s.width, s.height * 0.95)
    ..cubicTo(s.width * 0.7, s.height * 1.04, s.width * 0.5, s.height * 0.95, s.width * 0.3, s.height)
    ..close();
  canvas.drawPath(river, Paint()..color = const Color(0xFF8FD3E0));
}

void _paintTown(Canvas canvas, Size s) {
  _hill(canvas, s, _mid, [0.9, 0.7, 0.62, 0.6, 0.72]);
  void house(double x, double y, double w) {
    final left = s.width * x, top = s.height * y, width = s.width * w, h = s.height * 0.2;
    canvas.drawRect(Rect.fromLTWH(left, top, width, h), Paint()..color = _stone);
    canvas.drawPath(
      Path()
        ..moveTo(left - 4, top)
        ..lineTo(left + width / 2, top - h * 0.62)
        ..lineTo(left + width + 4, top)
        ..close(),
      Paint()..color = _roof,
    );
    final window = Paint()..color = _near;
    canvas
      ..drawRect(Rect.fromLTWH(left + width * 0.2, top + h * 0.3, width * 0.2, h * 0.3), window)
      ..drawRect(Rect.fromLTWH(left + width * 0.6, top + h * 0.3, width * 0.2, h * 0.3), window);
  }

  house(0.40, 0.56, 0.11);
  house(0.56, 0.5, 0.13);
  house(0.74, 0.57, 0.11);
  _hill(canvas, s, _near, [0.86, 0.8, 0.74, 0.72, 0.8]);
}
