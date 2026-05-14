import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Atmosphère "Boudoir sombre" :
///   - mesh gradient radial bordeaux → noir
///   - particules de poussière d'or qui dérivent vers le haut
///   - halo respirant (pulse 6 s, rythme cardiaque)
///
/// L'ancien nom [AnimatedBlobsBackground] est conservé pour ne casser aucun
/// import existant — c'est désormais une scène feutrée, pas un fond candy.
class AnimatedBlobsBackground extends StatefulWidget {
  const AnimatedBlobsBackground({
    super.key,
    this.child,
    this.particleCount = 60,
    this.showBreathingHalo = true,
  });

  final Widget? child;
  final int particleCount;
  final bool showBreathingHalo;

  // ── Compat API : ignorés ici, on garde la même signature. ────────────
  static const List<Color> defaultPaletteIgnored = [];

  @override
  State<AnimatedBlobsBackground> createState() =>
      _AnimatedBlobsBackgroundState();
}

class _AnimatedBlobsBackgroundState extends State<AnimatedBlobsBackground>
    with TickerProviderStateMixin {
  late final AnimationController _drift; // dérive lente des particules
  late final AnimationController _breath; // halo qui respire
  late final List<_Mote> _motes;

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();
    _breath = AnimationController(
      vsync: this,
      duration: AppMotion.breath,
    )..repeat(reverse: true);
    final rng = Random(7);
    _motes = List.generate(widget.particleCount, (_) => _Mote.random(rng));
  }

  @override
  void dispose() {
    _drift.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Mesh gradient radial bordeaux → noir.
        const DecoratedBox(
          decoration: BoxDecoration(gradient: AppColors.meshBackground),
          child: SizedBox.expand(),
        ),

        // 2. Halo respirant doré (rythme cardiaque, 6 s, jamais agressif).
        if (widget.showBreathingHalo)
          AnimatedBuilder(
            animation: _breath,
            builder: (_, __) {
              final t = Curves.easeInOutSine.transform(_breath.value);
              return CustomPaint(
                painter: _BreathingHaloPainter(progress: t),
                size: Size.infinite,
              );
            },
          ),

        // 3. Vignettage subtil pour creuser les bords (clair-obscur).
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [Colors.transparent, Color(0xCC000000)],
              stops: [0.55, 1.0],
              radius: 1.1,
            ),
          ),
          child: SizedBox.expand(),
        ),

        // 4. Poussière d'or qui dérive.
        AnimatedBuilder(
          animation: _drift,
          builder: (_, __) => CustomPaint(
            painter: _DustPainter(motes: _motes, t: _drift.value),
            size: Size.infinite,
          ),
        ),

        if (widget.child != null) widget.child!,
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Halo respirant
// ─────────────────────────────────────────────────────────────────────────────

class _BreathingHaloPainter extends CustomPainter {
  _BreathingHaloPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.42);
    final base = max(size.width, size.height) * 0.65;
    final radius = base * (0.92 + 0.08 * progress);
    final alpha = 0.10 + 0.06 * progress;

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.goldPrimary.withValues(alpha: alpha),
          AppColors.bloodRed.withValues(alpha: alpha * 0.6),
          Colors.transparent,
        ],
        stops: const [0, 0.55, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _BreathingHaloPainter old) =>
      old.progress != progress;
}

// ─────────────────────────────────────────────────────────────────────────────
// Poussière d'or
// ─────────────────────────────────────────────────────────────────────────────

class _Mote {
  _Mote({
    required this.startX,
    required this.phase,
    required this.speed,
    required this.size,
    required this.sway,
    required this.opacityBase,
  });

  final double startX; // 0..1
  final double phase; // 0..1
  final double speed; // 0.4..1.0
  final double size; // 0.6..2.4 px
  final double sway; // 0..40 px amplitude latérale
  final double opacityBase; // 0.15..0.55

  factory _Mote.random(Random r) => _Mote(
        startX: r.nextDouble(),
        phase: r.nextDouble(),
        speed: 0.4 + r.nextDouble() * 0.6,
        size: 0.6 + r.nextDouble() * 1.8,
        sway: 8 + r.nextDouble() * 32,
        opacityBase: 0.15 + r.nextDouble() * 0.4,
      );
}

class _DustPainter extends CustomPainter {
  _DustPainter({required this.motes, required this.t});
  final List<_Mote> motes;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
    for (final m in motes) {
      // Position verticale : descend de haut en bas (les motes "tombent
      // doucement" — le mouvement naturel pour de la poussière de bougie).
      final v = (m.phase + t * m.speed) % 1.0;
      final y = v * size.height;
      // Légère oscillation horizontale (sin lent, jamais frénétique).
      final x = m.startX * size.width + sin((v + m.phase) * 2 * pi) * m.sway;
      // Opacité qui pulse doucement, jamais à 0 brutal.
      final twinkle =
          0.65 + 0.35 * sin((v + m.phase) * 2 * pi * 1.5);
      final alpha = (m.opacityBase * twinkle).clamp(0.0, 0.6);
      glow.color = AppColors.goldHighlight.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), m.size, glow);
    }
  }

  @override
  bool shouldRepaint(covariant _DustPainter old) => old.t != t;
}
