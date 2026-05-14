import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/enums.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/animated_blobs_background.dart';
import '../../providers/settings_provider.dart';

class DifficultyPage extends ConsumerWidget {
  const DifficultyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Préliminaires')),
      body: AnimatedBlobsBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionTitle('Difficulté'),
                const SizedBox(height: 16),
                _DifficultyCard(
                  label: 'Effleurement',
                  glyph: '·',
                  description: 'Conversations légères, anecdotes innocentes.',
                  selected: settings.difficulty == ChallengeDifficulty.easy,
                  onTap: () {
                    Haptics.selection();
                    notifier.setDifficulty(ChallengeDifficulty.easy);
                  },
                ),
                const SizedBox(height: 12),
                _DifficultyCard(
                  label: 'Confidence',
                  glyph: '◊',
                  description: 'Aveux, gestes troublants, audace mesurée.',
                  selected: settings.difficulty == ChallengeDifficulty.medium,
                  onTap: () {
                    Haptics.selection();
                    notifier.setDifficulty(ChallengeDifficulty.medium);
                  },
                ),
                const SizedBox(height: 12),
                _DifficultyCard(
                  label: 'Tentation',
                  glyph: '❦',
                  description: 'Vertige, frissons, registre intime assumé.',
                  selected: settings.difficulty == ChallengeDifficulty.hard,
                  onTap: () {
                    Haptics.selection();
                    notifier.setDifficulty(ChallengeDifficulty.hard);
                  },
                ),
                const SizedBox(height: 36),
                const _SectionTitle('Atmosphères'),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: ChallengeCategory.values.map((c) {
                    final selected = settings.categories.contains(c);
                    return _CategoryChip(
                      ornament: c.ornament,
                      label: c.label,
                      selected: selected,
                      onTap: () {
                        Haptics.selection();
                        notifier.toggleCategory(c);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 36),
                const _SectionTitle('Cérémonial'),
                const SizedBox(height: 8),
                SwitchListTile(
                  value: settings.hapticsEnabled,
                  onChanged: notifier.setHaptics,
                  title: Text(
                    'Vibrations',
                    style: AppTheme.serif(size: 17, weight: FontWeight.w400),
                  ),
                  subtitle: const Text(
                    'Pulsation sous le pouce',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                SwitchListTile(
                  value: settings.soundEnabled,
                  onChanged: notifier.setSound,
                  title: Text(
                    'Sons feutrés',
                    style: AppTheme.serif(size: 17, weight: FontWeight.w400),
                  ),
                  contentPadding: EdgeInsets.zero,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Sablier',
                    style: AppTheme.serif(size: 17, weight: FontWeight.w400),
                  ),
                  subtitle: Text(
                    '${settings.actionTimerSeconds} secondes',
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                  trailing: SizedBox(
                    width: 160,
                    child: Slider(
                      value: settings.actionTimerSeconds.toDouble(),
                      min: 10,
                      max: 90,
                      divisions: 8,
                      onChanged: (v) => notifier.setTimer(v.toInt()),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () => context.go(AppRoutes.game),
                  child: const Text('OUVRIR LE BAL'),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.go(AppRoutes.players),
                  child: const Text('RETOUR AUX INVITÉS'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(
            text,
            style: AppTheme.serif(
              size: 22,
              weight: FontWeight.w400,
              letterSpacing: 2.5,
              color: AppColors.goldHighlight,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              height: 0.6,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.goldPrimary, Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      );
}

class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({
    required this.label,
    required this.glyph,
    required this.description,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final String glyph;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.md),
      onTap: onTap,
      splashColor: AppColors.goldPrimary.withValues(alpha: 0.08),
      highlightColor: AppColors.goldPrimary.withValues(alpha: 0.05),
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.curve,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceElev : AppColors.glassFill,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: selected
                ? AppColors.goldHighlight.withValues(alpha: 0.7)
                : AppColors.glassBorder,
            width: selected ? 1.2 : 0.8,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.goldPrimary.withValues(alpha: 0.6),
                  width: 0.8,
                ),
              ),
              child: Text(
                glyph,
                style: AppTheme.serif(
                  size: 22,
                  weight: FontWeight.w300,
                  color: AppColors.goldHighlight,
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTheme.serif(
                      size: 20,
                      weight: FontWeight.w400,
                      letterSpacing: 2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      letterSpacing: 0.4,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedOpacity(
              duration: AppMotion.normal,
              opacity: selected ? 1 : 0,
              child: const Icon(
                Icons.check,
                size: 18,
                color: AppColors.goldHighlight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.ornament,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String ornament;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: AppMotion.curve,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.goldPrimary : AppColors.glassFill,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          border: Border.all(
            color: selected ? AppColors.goldHighlight : AppColors.glassBorder,
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ornament,
              style: TextStyle(
                color: selected ? AppColors.bgBase : AppColors.goldHighlight,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              label.toUpperCase(),
              style: AppTheme.buttonLabel(
                size: 11,
                color: selected ? AppColors.bgBase : AppColors.textSecondary,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
