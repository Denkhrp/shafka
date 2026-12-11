import 'package:flutter/material.dart';

enum ClothingType { sweater, shirt, trousers, jacket, dress, skirt, sneaker, scarf }

/// Пастельний фон і колір силуету для кожного типу (з дизайну).
extension ClothingTypeStyle on ClothingType {
  Color get background => switch (this) {
        ClothingType.sweater => const Color(0xFFE8DCC8),
        ClothingType.trousers => const Color(0xFFC9D8EA),
        ClothingType.sneaker => const Color(0xFFD9D6E4),
        ClothingType.jacket => const Color(0xFFD6E5D2),
        ClothingType.dress => const Color(0xFFEBCDD8),
        ClothingType.scarf => const Color(0xFFE8D8C0),
        ClothingType.shirt => const Color(0xFFCCE2E5),
        ClothingType.skirt => const Color(0xFFD9CCE5),
      };

  /// Колір силуету в колажі комплекту (світлий верх, синій низ, фіолетове взуття).
  Color get previewColor => switch (this) {
        ClothingType.trousers || ClothingType.skirt => const Color(0xFF6F8DAE),
        ClothingType.sneaker => const Color(0xFF9A8CB0),
        _ => const Color(0xFFB89B76),
      };
}

/// Плоский силует одягу (малюється CustomPainter у квадраті 100×100).
class ClothingSilhouette extends StatelessWidget {
  const ClothingSilhouette({
    super.key,
    required this.type,
    required this.background,
    this.color = const Color(0xFF8B7355),
  });

  final ClothingType type;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SilhouettePainter(type, background, color),
      size: Size.infinite,
    );
  }
}

class _SilhouettePainter extends CustomPainter {
  _SilhouettePainter(this.type, this.background, this.color);

  final ClothingType type;
  final Color background;
  final Color color;

  Path _poly(List<List<double>> pts) {
    final p = Path()..moveTo(pts.first[0], pts.first[1]);
    for (final pt in pts.skip(1)) {
      p.lineTo(pt[0], pt[1]);
    }
    return p..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);

    final fill = Paint()..color = color;
    final detail = Paint()
      ..color = background
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    switch (type) {
      case ClothingType.sweater:
      case ClothingType.shirt:
        canvas.drawPath(
            _poly([
              [36, 24], [20, 32], [10, 50], [22, 57], [28, 49], [28, 78],
              [72, 78], [72, 49], [78, 57], [90, 50], [80, 32], [64, 24],
              [56, 31], [44, 31],
            ]),
            fill);
        break;
      case ClothingType.jacket:
        canvas.drawPath(
            _poly([
              [36, 22], [18, 30], [10, 74], [22, 76], [28, 48], [28, 82],
              [72, 82], [72, 48], [78, 76], [90, 74], [82, 30], [64, 22],
              [50, 34],
            ]),
            fill);
        canvas.drawLine(const Offset(50, 34), const Offset(50, 82), detail);
        break;
      case ClothingType.trousers:
        canvas.drawPath(
            _poly([
              [32, 20], [68, 20], [72, 82], [55, 82], [50, 46], [45, 82], [28, 82],
            ]),
            fill);
        break;
      case ClothingType.dress:
        canvas.drawPath(
            _poly([
              [42, 16], [46, 16], [47, 30], [53, 30], [54, 16], [58, 16],
              [60, 38], [72, 84], [28, 84], [40, 38],
            ]),
            fill);
        break;
      case ClothingType.skirt:
        canvas.drawPath(_poly([[36, 30], [64, 30], [76, 78], [24, 78]]), fill);
        break;
      case ClothingType.scarf:
        canvas.drawPath(
            _poly([
              [28, 28], [72, 28], [72, 40], [56, 40], [56, 78], [44, 78],
              [44, 40], [28, 40],
            ]),
            fill);
        break;
      case ClothingType.sneaker:
        canvas.drawPath(
            _poly([
              [10, 64], [10, 50], [28, 48], [40, 38], [50, 46], [68, 52],
              [88, 60], [90, 66], [90, 70], [10, 70],
            ]),
            fill);
        canvas.drawRect(const Rect.fromLTWH(10, 66, 80, 4),
            Paint()..color = const Color.fromRGBO(255, 255, 255, 0.55));
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SilhouettePainter old) =>
      old.type != type || old.background != background || old.color != color;
}
