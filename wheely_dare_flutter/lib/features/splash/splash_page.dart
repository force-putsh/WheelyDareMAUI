import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/animated_blobs_background.dart';
import '../../providers/database_provider.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _reveal;
  late final AnimationController _glow;
  late final AnimationController _emberSpin;

  late final Animation<double> _crestFade;
  late final Animation<double> _crestScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subFade;
  late final Animation<double> _ruleFade;
  late final Animation<double> _ruleWidth;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(
      vsync: this,
      duration: AppMotion.reveal,
    );
    _glow = AnimationController(
      vsync: this,
      duration: AppMotion.breath,
    )..repeat(reverse: true);
    _emberSpin = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 80),
    )..repeat();

    _crestFade = CurvedAnimation(
      parent: _reveal,
      curve: const Interval(0, 0.45, curve: AppMotion.curve),
    );
    _crestScale = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(
        parent: _reveal,
        curve: const Interval(0, 0.55, curve: AppMotion.curve),
      ),
    );
    _ruleFade = CurvedAnimation(
      parent: _reveal,
      curve: const Interval(0.35, 0.7, curve: AppMotion.curve),
    );
    _ruleWidth = CurvedAnimation(
      parent: _reveal,
      curve: const Interval(0.35, 0.85, curve: AppMotion.curve),
    );
    _titleFade = CurvedAnimation(
      parent: _reveal,
      curve: const Interval(0.45, 0.85, curve: AppMotion.curve),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _reveal,
        curve: const Interval(0.45, 0.85, curve: AppMotion.curve),
      ),
    );
    _subFade = CurvedAnimation(
      parent: _reveal,
      curve: const Interval(0.65, 1, curve: AppMotion.curve),
    );

    _reveal.forward();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await ref.read(databaseProvider).database;
    if (!mounted) return;
    await Future<void>.delayed(const Duration(milliseconds: 2400));
    if (!mounted) return;
    context.go(AppRoutes.players);
  }

  @override
  void dispose() {
    _reveal.dispose();
    _glow.dispose();
    _emberSpin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBlobsBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _crestFade,
                  child: ScaleTransition(
                    scale: _crestScale,
                    child: _Crest(glow: _glow, emberSpin: _emberSpin),
                  ),
                ),
                const SizedBox(height: 56),
                FadeTransition(
                  opacity: _ruleFade,
                  child: _GoldRule(width: _ruleWidth),
                ),
                const SizedBox(height: 28),
                SlideTransition(
                  position: _titleSlide,
                  child: FadeTransition(
                    opacity: _titleFade,
                    child: Text(
                      'WheelyDare',
                      textAlign: TextAlign.center,
                      style: AppTheme.serif(
                        size: 52,
                        weight: FontWeight.w300,
                        letterSpacing: 6,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _subFade,
                  child: Text(
                    'A C T I O N   ·   V É R I T É',
                    textAlign: TextAlign.center,
                    style: AppTheme.buttonLabel(
                      size: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const Spacer(flex: 4),
                FadeTransition(
                  opacity: _subFade,
                  child: _BreathingDot(glow: _glow),
                ),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _subFade,
                  child: Text(
                    'Patientez un instant',
                    style: AppTheme.serif(
                      size: 14,
                      weight: FontWeight.w300,
                      letterSpacing: 2,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Médaillon central — monogramme serif, anneaux d'or, halo respirant.
// ─────────────────────────────────────────────────────────────────────────────

class _Crest extends StatelessWidget {
  const _Crest({required this.glow, required this.emberSpin});
  final AnimationController glow;
  final AnimationController emberSpin;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Halo doré qui respire lentement (cardiaque).
          AnimatedBuilder(
            animation: glow,
            builder: (_, __) {
              final t = Curves.easeInOutSine.transform(glow.value);
              return Container(
                width: 220 + 16 * t,
                height: 220 + 16 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.goldPrimary.withValues(alpha: 0.18 + 0.10 * t),
                      AppColors.bloodRed.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                    stops: const [0, 0.55, 1],
                  ),
                ),
              );
            },
          ),
          // Anneau d'or extérieur fin (cisèlement patiné).
          CustomPaint(
            size: const Size(192, 192),
            painter: _GoldRingPainter(strokeWidth: 0.8, radiusInset: 0),
          ),
          // Anneau d'or intérieur avec lignes courtes (étoile à 8 branches).
          AnimatedBuilder(
            animation: emberSpin,
            builder: (_, __) => Transform.rotate(
              angle: emberSpin.value * 2 * pi,
              child: CustomPaint(
                size: const Size(160, 160),
                painter: _StarRayPainter(),
              ),
            ),
          ),
          // Anneau d'or intérieur fin.
          CustomPaint(
            size: const Size(132, 132),
            painter: _GoldRingPainter(strokeWidth: 0.6, radiusInset: 0),
          ),
          // Monogramme "W·D" en serif italique.
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'W',
                  style: AppTheme.serif(
                    size: 56,
                    weight: FontWeight.w300,
                    color: AppColors.goldHighlight,
                    letterSpacing: 0,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.goldHighlight,
                    ),
                  ),
                ),
                Text(
                  'D',
                  style: AppTheme.serif(
                    size: 56,
                    weight: FontWeight.w300,
                    color: AppColors.goldHighlight,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldRingPainter extends CustomPainter {
  _GoldRingPainter({required this.strokeWidth, this.radiusInset = 0});
  final double strokeWidth;
  final double radiusInset;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - radiusInset;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = const SweepGradient(
        colors: [
          AppColors.goldPale,
          AppColors.goldHighlight,
          AppColors.goldPale,
          AppColors.goldPrimary,
          AppColors.goldPale,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _GoldRingPainter old) =>
      old.strokeWidth != strokeWidth || old.radiusInset != radiusInset;
}

class _StarRayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.width / 2;
    final inner = outer - 14;
    const branches = 16;

    final paint = Paint()
      ..color = AppColors.goldPrimary.withValues(alpha: 0.55)
      ..strokeWidth = 0.6
      ..isAntiAlias = true;

    for (int i = 0; i < branches; i++) {
      final angle = (i / branches) * 2 * pi;
      final a = center + Offset(cos(angle) * inner, sin(angle) * inner);
      final b = center + Offset(cos(angle) * outer, sin(angle) * outer);
      canvas.drawLine(a, b, paint);
    }

    // Quatre éclats plus longs aux points cardinaux.
    final majorPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          AppColors.goldHighlight,
          AppColors.goldPrimary,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outer))
      ..strokeWidth = 0.9
      ..isAntiAlias = true;
    for (int k = 0; k < 4; k++) {
      final angle = k * pi / 2;
      final a = center + Offset(cos(angle) * (inner - 6), sin(angle) * (inner - 6));
      final b = center + Offset(cos(angle) * (outer + 4), sin(angle) * (outer + 4));
      canvas.drawLine(a, b, majorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─────────────────────────────────────────────────────────────────────────────
// Trait d'or qui se déploie lentement de chaque côté du titre.
// ─────────────────────────────────────────────────────────────────────────────

class _GoldRule extends StatelessWidget {
  const _GoldRule({required this.width});
  final Animation<double> width;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: width,
      builder: (_, __) {
        final w = 160.0 * width.value;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: w,
              height: 0.6,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, AppColors.goldPrimary],
                ),
              ),
            ),
            const SizedBox(width: 14),
            const _Diamond(),
            const SizedBox(width: 14),
            Container(
              width: w,
              height: 0.6,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.goldPrimary, Colors.transparent],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Diamond extends StatelessWidget {
  const _Diamond();
  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: pi / 4,
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: AppColors.goldHighlight,
          boxShadow: [
            BoxShadow(
              color: AppColors.goldHighlight.withValues(alpha: 0.6),
              blurRadius: 6,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Indicateur de chargement : un seul point doré qui respire.
// ─────────────────────────────────────────────────────────────────────────────

class _BreathingDot extends StatelessWidget {
  const _BreathingDot({required this.glow});
  final AnimationController glow;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: glow,
      builder: (_, __) {
        final t = Curves.easeInOutSine.transform(glow.value);
        return Container(
          width: 8 + 6 * t,
          height: 8 + 6 * t,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.goldHighlight.withValues(alpha: 0.7 + 0.3 * t),
            boxShadow: [
              BoxShadow(
                color: AppColors.goldPrimary.withValues(alpha: 0.4 + 0.3 * t),
                blurRadius: 18 + 10 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}
