import 'package:flutter/material.dart';
import 'package:my_samples/core/constants/app_colors.dart';
import 'package:my_samples/core/theme/theme_controller.dart';

/// Option A Dynamic Brand Logo featuring Option 1 ("Play Gift"):
/// Renders a crisp monochrome white gift-box with a negative-space creator play
/// triangle inside a rounded badge whose gradient and shadow automatically
/// follow the active color theme.
class BrandLogo extends StatelessWidget {
  final double size;
  final double? borderRadius;

  const BrandLogo({
    super.key,
    this.size = 48,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? (size * 0.27);
    return ListenableBuilder(
      listenable: ThemeController(),
      builder: (context, _) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: AppColors.analyticsGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(radius),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.26),
                blurRadius: size * 0.24,
                offset: Offset(0, size * 0.08),
              ),
            ],
          ),
          child: Transform.scale(
            scale: 1.10,
            child: CustomPaint(
              size: Size(size, size),
              painter: const PlayGiftLogoPainter(),
            ),
          ),
        );
      },
    );
  }
}

/// Vector painter for the MySample "Play Gift" brand mark.
class PlayGiftLogoPainter extends CustomPainter {
  final Color color;

  const PlayGiftLogoPainter({this.color = Colors.white});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final bowPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.056
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // 1. Ribbon bow at top (symmetric clean loops)
    final leftBow = Path()
      ..moveTo(w * 0.485, h * 0.338)
      ..cubicTo(
        w * 0.34,
        h * 0.34,
        w * 0.31,
        h * 0.20,
        w * 0.405,
        h * 0.205,
      )
      ..cubicTo(
        w * 0.47,
        h * 0.21,
        w * 0.485,
        h * 0.295,
        w * 0.485,
        h * 0.338,
      );

    final rightBow = Path()
      ..moveTo(w * 0.515, h * 0.338)
      ..cubicTo(
        w * 0.66,
        h * 0.34,
        w * 0.69,
        h * 0.20,
        w * 0.595,
        h * 0.205,
      )
      ..cubicTo(
        w * 0.53,
        h * 0.21,
        w * 0.515,
        h * 0.295,
        w * 0.515,
        h * 0.338,
      );

    canvas.drawPath(leftBow, bowPaint);
    canvas.drawPath(rightBow, bowPaint);

    // 2. Gift box lid
    final lidPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(w * 0.215, h * 0.342, w * 0.785, h * 0.448),
          Radius.circular(w * 0.042),
        ),
      );
    canvas.drawPath(lidPath, fillPaint);

    // 3. Gift box body with rounded play-triangle negative cutout
    final boxRect = Rect.fromLTRB(w * 0.252, h * 0.472, w * 0.748, h * 0.802);
    final boxBodyPath = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          boxRect,
          topLeft: Radius.circular(w * 0.014),
          topRight: Radius.circular(w * 0.014),
          bottomLeft: Radius.circular(w * 0.062),
          bottomRight: Radius.circular(w * 0.062),
        ),
      );

    final playPath = _buildRoundedPlayTriangle(
      Offset(w * 0.436, h * 0.545),
      Offset(w * 0.436, h * 0.729),
      Offset(w * 0.598, h * 0.637),
      w * 0.022,
    );

    final finalBodyPath = Path.combine(
      PathOperation.difference,
      boxBodyPath,
      playPath,
    );
    canvas.drawPath(finalBodyPath, fillPaint);
  }

  /// Builds a triangle path with smoothly rounded vertices.
  Path _buildRoundedPlayTriangle(
    Offset p1,
    Offset p2,
    Offset p3,
    double radius,
  ) {
    final pts = [p1, p2, p3];
    final path = Path();

    for (var i = 0; i < 3; i++) {
      final prev = pts[(i + 2) % 3];
      final curr = pts[i];
      final next = pts[(i + 1) % 3];

      final v1 = (prev - curr);
      final v2 = (next - curr);
      final d1 = v1.distance;
      final d2 = v2.distance;

      final start = curr + (v1 / d1) * radius;
      final end = curr + (v2 / d2) * radius;

      if (i == 0) {
        path.moveTo(start.dx, start.dy);
      } else {
        path.lineTo(start.dx, start.dy);
      }
      path.quadraticBezierTo(curr.dx, curr.dy, end.dx, end.dy);
    }

    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant PlayGiftLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
