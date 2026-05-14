import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/player.dart';

/// Roue de boudoir : segments alternés bordeaux / or vieilli, bordure d'or fin,
/// hub central en or patiné. Aucune couleur vive.
class WheelPainter extends CustomPainter {
  WheelPainter({required this.players, required this.rotationDegrees});
  final List<Player> players;
  final double rotationDegrees;

  @override
  void paint(Canvas canvas, Size size) {
    if (players.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 10;
    final segmentAngle = 2 * pi / players.length;

    // Halo sombre extérieur pour creuser le clair-obscur.
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.goldPrimary.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius + 22));
    canvas.drawCircle(center, radius + 22, halo);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationDegrees * pi / 180);

    for (int i = 0; i < players.length; i++) {
      final startAngle = i * segmentAngle;
      // Alternance bordeaux / or pour un rythme rituel.
      final color = AppColors.wheelPalette[i % AppColors.wheelPalette.length];

      final segPaint = Paint()
        ..color = color
        ..isAntiAlias = true;

      final path = Path()
        ..moveTo(0, 0)
        ..arcTo(
          Rect.fromCircle(center: Offset.zero, radius: radius),
          startAngle,
          segmentAngle,
          false,
        )
        ..close();
      canvas.drawPath(path, segPaint);

      // Filet d'or séparateur très fin entre les segments.
      final separator = Paint()
        ..color = AppColors.goldPrimary.withValues(alpha: 0.55)
        ..strokeWidth = 0.6
        ..style = PaintingStyle.stroke;
      final endAngle = startAngle + segmentAngle;
      canvas.drawLine(
        Offset.zero,
        Offset(cos(endAngle) * radius, sin(endAngle) * radius),
        separator,
      );

      // Nom en Cormorant italique pour le registre intime.
      canvas.save();
      final textAngle = startAngle + segmentAngle / 2;
      canvas.rotate(textAngle);
      // Choix de la couleur de texte : crème sur fond bordeaux, sombre sur or.
      final isGoldSegment = color == AppColors.goldPrimary ||
          color == AppColors.goldPale;
      final textColor =
          isGoldSegment ? AppColors.bgBase : AppColors.textPrimary;
      final tp = TextPainter(
        text: TextSpan(
          text: players[i].name,
          style: TextStyle(
            color: textColor,
            fontSize: 14,
            fontFamily: 'serif',
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w400,
            letterSpacing: 1.5,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: radius * 0.78);
      final dx = radius * 0.58;
      tp.paint(canvas, Offset(dx - tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    canvas.restore();

    // Anneau d'or extérieur (cisèlement patiné).
    final outerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = const SweepGradient(
        colors: [
          AppColors.goldPale,
          AppColors.goldHighlight,
          AppColors.goldPale,
          AppColors.goldPrimary,
          AppColors.goldPale,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, outerRing);

    // Anneau intérieur fin (ourlet).
    final innerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = AppColors.goldPrimary.withValues(alpha: 0.5);
    canvas.drawCircle(center, radius - 6, innerRing);

    // Hub central : double cercle d'or.
    final hubOuter = Paint()..color = AppColors.surfaceElev;
    canvas.drawCircle(center, 16, hubOuter);
    final hubRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = AppColors.goldPrimary;
    canvas.drawCircle(center, 16, hubRing);
    final hubGem = Paint()
      ..shader = const RadialGradient(
        colors: [AppColors.goldHighlight, AppColors.goldPrimary],
      ).createShader(Rect.fromCircle(center: center, radius: 8));
    canvas.drawCircle(center, 8, hubGem);
  }

  @override
  bool shouldRepaint(covariant WheelPainter old) =>
      old.rotationDegrees != rotationDegrees || old.players != players;
}
