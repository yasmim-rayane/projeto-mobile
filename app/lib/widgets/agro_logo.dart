import 'package:material_ui/material_ui.dart';

class AgroLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const AgroLogo({
    super.key,
    this.size = 84,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                right: size * 0.46,
                child: CustomPaint(
                  painter: _LeafWaterPainter(isBlue: true),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                left: size * 0.46,
                child: CustomPaint(
                  painter: _LeafWaterPainter(isBlue: false),
                ),
              ),
            ],
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: size * 0.34,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
              children: [
                TextSpan(
                  text: 'Agro',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFF1B5E20),
                  ),
                ),
                TextSpan(
                  text: 'Campo',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFF66BB6A)
                        : const Color(0xFF388E3C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LeafWaterPainter extends CustomPainter {
  final bool isBlue;
  _LeafWaterPainter({required this.isBlue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final path = Path();

    if (isBlue) {
      paint.shader = const LinearGradient(
        colors: [Color(0xFF4DA3FF), Color(0xFF90CAF9)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);

      path.moveTo(size.width, 0);
      path.cubicTo(size.width * 0.5, size.height * 0.1, 0, size.height * 0.3, 0, size.height * 0.5);
      path.cubicTo(0, size.height * 0.75, size.width * 0.4, size.height * 0.95, size.width * 0.85, size.height);
      path.cubicTo(size.width * 0.85, size.height * 0.9, size.width * 0.55, size.height * 0.65, size.width * 0.55, size.height * 0.45);
      path.cubicTo(size.width * 0.55, size.height * 0.25, size.width * 0.8, size.height * 0.1, size.width, 0);
    } else {
      paint.shader = const LinearGradient(
        colors: [Color(0xFF388E3C), Color(0xFF66BB6A)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ).createShader(Offset.zero & size);

      path.moveTo(0, 0);
      path.cubicTo(size.width * 0.5, size.height * 0.1, size.width, size.height * 0.3, size.width, size.height * 0.5);
      path.cubicTo(size.width, size.height * 0.75, size.width * 0.6, size.height * 0.95, size.width * 0.15, size.height);
      path.cubicTo(size.width * 0.15, size.height * 0.9, size.width * 0.45, size.height * 0.65, size.width * 0.45, size.height * 0.45);
      path.cubicTo(size.width * 0.45, size.height * 0.25, size.width * 0.2, size.height * 0.1, 0, 0);
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}