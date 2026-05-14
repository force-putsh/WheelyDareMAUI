import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/enums.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/animated_blobs_background.dart';
import '../../providers/game_provider.dart';
import '../../providers/settings_provider.dart';
import 'widgets/challenge_dialog.dart';
import 'widgets/spin_wheel.dart';

class GamePage extends ConsumerStatefulWidget {
  const GamePage({super.key});

  @override
  ConsumerState<GamePage> createState() => _GamePageState();
}

class _GamePageState extends ConsumerState<GamePage> {
  final ValueNotifier<int> _spinTrigger = ValueNotifier<int>(0);

  @override
  void dispose() {
    _spinTrigger.dispose();
    super.dispose();
  }

  void _spin() {
    Haptics.medium();
    ref.read(gameControllerProvider.notifier).startSpin();
    _spinTrigger.value++;
  }

  Future<void> _pick(ChallengeType type) async {
    Haptics.light();
    await ref.read(gameControllerProvider.notifier).pickChallenge(type);
    if (!mounted) return;
    final state = ref.read(gameControllerProvider);
    if (state.currentChallenge != null && state.currentPlayer != null) {
      _showChallenge();
    } else if (state.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.error!)),
      );
    }
  }

  void _showChallenge() {
    final game = ref.read(gameControllerProvider);
    final timer = ref.read(settingsProvider).actionTimerSeconds;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'challenge',
      barrierColor: AppColors.bgBase.withValues(alpha: 0.85),
      transitionDuration: AppMotion.normal,
      pageBuilder: (_, __, ___) => ChallengeDialog(
        player: game.currentPlayer!,
        challenge: game.currentChallenge!,
        timerSeconds: timer,
        onResolved: (outcome) async {
          Navigator.of(context).pop();
          if (outcome == ChallengeOutcome.completed) {
            Haptics.heavy();
          } else {
            Haptics.light();
          }
          await ref.read(gameControllerProvider.notifier).resolve(outcome);
        },
      ),
      transitionBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.curve,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final players = ref.watch(activePlayersProvider);
    final game = ref.watch(gameControllerProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          game.round == 0 ? 'Le Salon' : 'Tour ${_roman(game.round)}',
        ),
        actions: [
          IconButton(
            tooltip: 'Invités',
            onPressed: () => context.push('${AppRoutes.players}?from=game'),
            icon: const Icon(Icons.people_alt_outlined),
          ),
          IconButton(
            tooltip: 'Cérémonial',
            onPressed: () => context.push(AppRoutes.difficulty),
            icon: const Icon(Icons.tune),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedBlobsBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              children: [
                _StatusBanner(game: game, settings: settings),
                const SizedBox(height: 18),
                Expanded(
                  child: Center(
                    child: players.length < 2
                        ? _EmptyHint()
                        : SpinWheel(
                            players: players,
                            spinTrigger: _spinTrigger,
                            onStop: (player, _) {
                              Haptics.heavy();
                              ref
                                  .read(gameControllerProvider.notifier)
                                  .onSpinCompleted(player);
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                _ActionButtons(
                  canSpin: players.length >= 2 &&
                      game.phase != GamePhase.spinning &&
                      game.phase != GamePhase.presenting,
                  canChoose: game.phase == GamePhase.selected,
                  onSpin: _spin,
                  onTruth: () => _pick(ChallengeType.truth),
                  onDare: () => _pick(ChallengeType.dare),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _roman(int n) {
    const numerals = [
      'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX', 'X',
    ];
    return n >= 1 && n <= numerals.length ? numerals[n - 1] : '$n';
  }
}

class _EmptyHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '◊',
          style: AppTheme.serif(
            size: 36,
            weight: FontWeight.w300,
            color: AppColors.goldHighlight,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Le salon est encore vide',
          style: AppTheme.serif(
            size: 20,
            weight: FontWeight.w300,
            color: AppColors.textPrimary,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Invitez deux personnes au moins',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.game, required this.settings});
  final GameState game;
  final GameSettings settings;

  @override
  Widget build(BuildContext context) {
    final String overline;
    final String message;
    if (game.phase == GamePhase.spinning) {
      overline = 'P A T I E N C E';
      message = 'La roue se livre…';
    } else if (game.currentPlayer != null) {
      overline = 'À   V O U S';
      message = game.currentPlayer!.name;
    } else {
      overline = 'I N V I T A T I O N';
      message = 'Faites tourner la roue';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
      decoration: BoxDecoration(
        color: AppColors.glassFill,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.glassBorder, width: 0.8),
      ),
      child: Column(
        children: [
          Text(
            overline,
            style: AppTheme.buttonLabel(
              size: 10,
              color: AppColors.goldHighlight,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: AppMotion.normal,
            switchInCurve: AppMotion.curve,
            child: Text(
              message,
              key: ValueKey(message),
              textAlign: TextAlign.center,
              style: AppTheme.serif(
                size: 24,
                weight: FontWeight.w300,
                letterSpacing: 2,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(width: 36, height: 0.6, color: AppColors.goldPrimary),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              _MetaChip(label: settings.difficulty.label.toUpperCase()),
              for (final c in settings.categories)
                _MetaChip(label: '${c.ornament}  ${c.label.toUpperCase()}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.bgBase.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(
            color: AppColors.goldPrimary.withValues(alpha: 0.3),
            width: 0.6,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.buttonLabel(
            size: 9.5,
            color: AppColors.textSecondary,
          ),
        ),
      );
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.canSpin,
    required this.canChoose,
    required this.onSpin,
    required this.onTruth,
    required this.onDare,
  });
  final bool canSpin;
  final bool canChoose;
  final VoidCallback onSpin;
  final VoidCallback onTruth;
  final VoidCallback onDare;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SpinButton(enabled: canSpin, onPressed: onSpin),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: canChoose ? onTruth : null,
                child: const Text('VÉRITÉ'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: canChoose ? onDare : null,
                child: const Text('ACTION'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SpinButton extends StatelessWidget {
  const _SpinButton({required this.enabled, required this.onPressed});
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.curve,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          gradient: enabled
              ? const LinearGradient(
                  colors: [
                    AppColors.goldHighlight,
                    AppColors.goldPrimary,
                    AppColors.goldPale,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: enabled ? null : AppColors.glassFill,
          border: Border.all(
            color: enabled
                ? AppColors.goldHighlight.withValues(alpha: 0.7)
                : AppColors.glassBorder,
            width: 0.8,
          ),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColors.goldPrimary.withValues(alpha: 0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: TextButton(
          onPressed: enabled ? onPressed : null,
          style: TextButton.styleFrom(
            foregroundColor: enabled ? AppColors.bgBase : AppColors.textMuted,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
          ),
          child: Text(
            'FAIRE TOURNER',
            style: AppTheme.buttonLabel(
              size: 13,
              weight: FontWeight.w600,
              color: enabled ? AppColors.bgBase : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
