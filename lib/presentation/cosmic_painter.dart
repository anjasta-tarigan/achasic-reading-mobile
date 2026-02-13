import 'dart:math';

import 'package:flutter/material.dart';
import 'package:reading_apps/core/colors.dart';

class CosmicPainter extends CustomPainter {
  const CosmicPainter({required this.twinkle});

  final double twinkle;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    _drawStars(canvas, size);
    _drawOrbitRings(canvas, cx, cy, size);
    _drawHexagon(canvas, cx, cy, size);
    _drawTriangles(canvas, cx, cy, size);
    _drawDiamonds(canvas, cx, cy, size);
    _drawCenterGlow(canvas, cx, cy);
  }

  void _drawStars(Canvas canvas, Size size) {
    final starPaint = Paint();
    final rng = Random(42);
    for (var i = 0; i < 80; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = rng.nextDouble() * 1.5 + 0.5;
      final phase = sin(twinkle * pi * 2 + i) * 0.35 + 0.65;
      starPaint.color = AppColors.starWhite.withValues(
        alpha: phase.clamp(0.0, 1.0),
      );
      canvas.drawCircle(Offset(x, y), r, starPaint);
    }
  }

  void _drawOrbitRings(Canvas canvas, double cx, double cy, Size size) {
    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const angles = [0.0, pi / 3, 2 * pi / 3];
    const alphas = [0.25, 0.35, 0.18];

    for (var i = 0; i < 3; i++) {
      final radius = (size.shortestSide * 0.14) * (i + 1);
      orbitPaint.color = AppColors.stellarCyan.withValues(alpha: alphas[i]);

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(angles[i]);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: radius * 2,
          height: radius * 1.15,
        ),
        orbitPaint,
      );
      canvas.restore();
    }
  }

  void _drawHexagon(Canvas canvas, double cx, double cy, Size size) {
    final hexPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = AppColors.nebulaPurple.withValues(alpha: 0.5);

    final radius = size.shortestSide * 0.12;
    final path = Path();

    for (var i = 0; i < 6; i++) {
      final angle = (pi / 3) * i - pi / 6;
      final x = cx + radius * cos(angle);
      final y = cy + radius * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, hexPaint);
  }

  void _drawTriangles(Canvas canvas, double cx, double cy, Size size) {
    final triPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const offsets = [
      Offset(-0.18, -0.22),
      Offset(0.20, -0.15),
      Offset(0.0, 0.24),
    ];
    const alphas = [0.4, 0.5, 0.35];

    for (var t = 0; t < 3; t++) {
      final tcx = cx + offsets[t].dx * size.shortestSide;
      final tcy = cy + offsets[t].dy * size.shortestSide;
      final triRadius = size.shortestSide * 0.055;

      triPaint.color = AppColors.cosmicGold.withValues(alpha: alphas[t]);

      final path = Path();
      for (var i = 0; i < 3; i++) {
        final angle = (2 * pi / 3) * i - pi / 2;
        final x = tcx + triRadius * cos(angle);
        final y = tcy + triRadius * sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, triPaint);
    }
  }

  void _drawDiamonds(Canvas canvas, double cx, double cy, Size size) {
    final diamondPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = AppColors.stellarCyan.withValues(alpha: 0.3);

    const positions = [
      Offset(-0.28, 0.05),
      Offset(0.30, 0.08),
      Offset(0.12, -0.30),
      Offset(-0.10, 0.32),
    ];

    for (final pos in positions) {
      final dx = cx + pos.dx * size.shortestSide;
      final dy = cy + pos.dy * size.shortestSide;
      final s = size.shortestSide * 0.025;

      final path = Path()
        ..moveTo(dx, dy - s)
        ..lineTo(dx + s * 0.6, dy)
        ..lineTo(dx, dy + s)
        ..lineTo(dx - s * 0.6, dy)
        ..close();
      canvas.drawPath(path, diamondPaint);
    }
  }

  void _drawCenterGlow(Canvas canvas, double cx, double cy) {
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.stellarCyan.withValues(alpha: 0.25),
          AppColors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 60));

    canvas.drawCircle(Offset(cx, cy), 60, glowPaint);
  }

  @override
  bool shouldRepaint(CosmicPainter oldDelegate) {
    return oldDelegate.twinkle != twinkle;
  }
}
