import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/player.dart';
import 'wheel_painter.dart';

typedef OnWheelStop = void Function(Player selected, double finalAngle);

class SpinWheel extends StatefulWidget {
  const SpinWheel({
    super.key,
    required this.players,
    required this.onStop,
    required this.spinTrigger,
  });

  final List<Player> players;
  final OnWheelStop onStop;
  final ValueNotifier<int> spinTrigger;

  @override
  State<SpinWheel> createState() => _SpinWheelState();
}

class _SpinWheelState extends State<SpinWheel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _animation;
  final Random _random = Random();
  double _currentAngle = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _animation = const AlwaysStoppedAnimation<double>(0);
    widget.spinTrigger.addListener(_spin);
  }

  @override
  void dispose() {
    widget.spinTrigger.removeListener(_spin);
    _controller.dispose();
    super.dispose();
  }

  void _spin() {
    if (_controller.isAnimating || widget.players.isEmpty) return;
    final extraTurns = 4 + _random.nextInt(4);
    final extraOffset = _random.nextDouble() * 360;
    final target = _currentAngle + extraTurns * 360 + extraOffset;

    _animation = Tween<double>(begin: _currentAngle, end: target).animate(
      CurvedAnimation(parent: _controller, curve: Curves.decelerate),
    );

    _controller
      ..reset()
      ..forward().whenComplete(() {
        _currentAngle = target % 360;
        final selected = _playerFromAngle(_currentAngle);
        widget.onStop(selected, _currentAngle);
      });
  }

  Player _playerFromAngle(double angleDegrees) {
    // L'aiguille est ancrée en haut du Stack → elle pointe à 270° (12 h).
    // Les segments sont dessinés à partir de 0° (3 h) en sens horaire.
    // Le segment sous l'aiguille a pour index i tel que :
    //   i*segment + rotation ≤ 270 < (i+1)*segment + rotation  (mod 360)
    // soit i = floor(((270 - rotation) mod 360) / segment).
    // Dart : `%` sur un dividende négatif et un diviseur positif retourne
    // toujours un résultat dans [0, 360), donc pas besoin de normaliser.
    final segment = 360.0 / widget.players.length;
    final normalized = (270 - angleDegrees) % 360;
    final index = (normalized / segment).floor() % widget.players.length;
    return widget.players[index];
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (_, __) => CustomPaint(
              size: Size.infinite,
              painter: WheelPainter(
                players: widget.players,
                rotationDegrees: _animation.value,
              ),
            ),
          ),
          // Aiguille en haut
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: CustomPaint(
                size: const Size(34, 28),
                painter: _PointerPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.goldHighlight, AppColors.goldPrimary],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size)
      ..isAntiAlias = true;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = AppColors.goldPale;
    final shadow = Paint()
      ..color = AppColors.bgBase.withValues(alpha: 0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, shadow);
    canvas.drawPath(path, paint);
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
