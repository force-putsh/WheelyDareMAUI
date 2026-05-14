import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/enums.dart';
import '../../../data/models/challenge.dart';
import '../../../data/models/player.dart';
import 'action_timer.dart';

class ChallengeDialog extends StatelessWidget {
  const ChallengeDialog({
    super.key,
    required this.player,
    required this.challenge,
    required this.timerSeconds,
    required this.onResolved,
  });

  final Player player;
  final Challenge challenge;
  final int timerSeconds;
  final ValueChanged<ChallengeOutcome> onResolved;

  @override
  Widget build(BuildContext context) {
    final isTruth = challenge.type == ChallengeType.truth;
    final accent =
        isTruth ? AppColors.goldHighlight : AppColors.bloodRed;
    final overlineLabel = isTruth ? 'V É R I T É' : 'A C T I O N';

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(26, 28, 26, 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(
            color: AppColors.glassBorder,
            width: 0.8,
          ),
          gradient: const LinearGradient(
            colors: [AppColors.surface, AppColors.surfaceElev],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.25),
              blurRadius: 40,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bandeau supérieur : ornement + catégorie · difficulté
            Row(
              children: [
                _GlyphBadge(
                  glyph: challenge.category.ornament,
                  color: accent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${challenge.category.label}  ·  ${challenge.difficulty.label}',
                    style: AppTheme.buttonLabel(
                      size: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                _Monogram(name: player.name),
              ],
            ),
            const SizedBox(height: 26),
            // Titre principal en serif italique, lettre-espacement généreux
            Center(
              child: Text(
                overlineLabel,
                style: AppTheme.buttonLabel(
                  size: 12,
                  color: accent,
                  weight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                player.name,
                style: AppTheme.serif(
                  size: 26,
                  weight: FontWeight.w300,
                  letterSpacing: 2,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Filet d'or
            Center(
              child: Container(
                width: 70,
                height: 0.6,
                color: AppColors.goldPrimary,
              ),
            ),
            const SizedBox(height: 22),
            // Texte du défi en serif, ton littéraire
            Text(
              challenge.text,
              textAlign: TextAlign.center,
              style: AppTheme.serif(
                size: 19,
                weight: FontWeight.w300,
                style: FontStyle.normal,
                letterSpacing: 0.4,
                color: AppColors.textPrimary,
              ).copyWith(height: 1.45),
            ),
            const SizedBox(height: 24),
            if (!isTruth && timerSeconds > 0) ...[
              Center(
                child: ActionTimer(
                  seconds: timerSeconds,
                  onElapsed: () => onResolved(ChallengeOutcome.skipped),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onResolved(ChallengeOutcome.refused),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textMuted,
                      side: const BorderSide(
                        color: AppColors.glassBorder,
                        width: 0.8,
                      ),
                    ),
                    child: const Text('REFUSER'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onResolved(ChallengeOutcome.skipped),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(
                        color: AppColors.glassBorder,
                        width: 0.8,
                      ),
                    ),
                    child: const Text('PASSER'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () => onResolved(ChallengeOutcome.completed),
              child: const Text('ACCOMPLI'),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlyphBadge extends StatelessWidget {
  const _GlyphBadge({required this.glyph, required this.color});
  final String glyph;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: color.withValues(alpha: 0.6),
          width: 0.8,
        ),
      ),
      child: Text(
        glyph,
        style: AppTheme.serif(
          size: 16,
          weight: FontWeight.w300,
          color: color,
        ),
      ),
    );
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '·' : name.characters.first.toUpperCase();
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.glassFill,
        border: Border.all(
          color: AppColors.goldPrimary.withValues(alpha: 0.5),
          width: 0.8,
        ),
      ),
      child: Text(
        initial,
        style: AppTheme.serif(
          size: 17,
          weight: FontWeight.w400,
          color: AppColors.goldHighlight,
          letterSpacing: 0,
        ),
      ),
    );
  }
}
