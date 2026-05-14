import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ActionTimer extends StatefulWidget {
  const ActionTimer({super.key, required this.seconds, required this.onElapsed});
  final int seconds;
  final VoidCallback onElapsed;

  @override
  State<ActionTimer> createState() => _ActionTimerState();
}

class _ActionTimerState extends State<ActionTimer> {
  late int _remaining = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _remaining--);
      if (_remaining <= 0) {
        t.cancel();
        widget.onElapsed();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.seconds == 0 ? 0.0 : _remaining / widget.seconds;
    final color = _remaining <= 5 ? AppColors.hard : AppColors.dareLight;

    return Row(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 4,
                color: color,
                backgroundColor: AppColors.elevated,
              ),
            ),
            Text(
              '$_remaining',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        const Text('Temps restant', style: TextStyle(color: AppColors.textSecondary)),
      ],
    );
  }
}
