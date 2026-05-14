import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/haptics.dart';
import '../../core/widgets/animated_blobs_background.dart';
import '../../data/models/player.dart';
import '../../data/repositories/player_repository.dart';
import '../../providers/players_provider.dart';

class PlayersPage extends ConsumerStatefulWidget {
  const PlayersPage({super.key, this.fromGame = false});
  final bool fromGame;

  @override
  ConsumerState<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends ConsumerState<PlayersPage> {
  final TextEditingController _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _ctrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Un prénom, je vous prie.');
      return;
    }
    try {
      await ref.read(playersProvider.notifier).addPlayer(name);
      _ctrl.clear();
      setState(() => _error = null);
      Haptics.light();
    } on DuplicatePlayerException {
      setState(() => _error = 'Ce nom est déjà parmi nous.');
    } catch (e) {
      setState(() => _error = 'Erreur : $e');
    }
  }

  void _continue(List<Player> players) {
    if (players.length < 2) {
      setState(() => _error = 'Deux invités au minimum.');
      return;
    }
    if (widget.fromGame) {
      context.go(AppRoutes.game);
    } else {
      context.go(AppRoutes.difficulty);
    }
  }

  @override
  Widget build(BuildContext context) {
    final playersAsync = ref.watch(playersProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Les Invités'),
        actions: [
          IconButton(
            tooltip: 'Mémoires',
            onPressed: () => context.push(AppRoutes.stats),
            icon: const Icon(Icons.history_edu_outlined),
          ),
          IconButton(
            tooltip: 'Recueil des défis',
            onPressed: () => context.push(AppRoutes.editor),
            icon: const Icon(Icons.menu_book_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedBlobsBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                _AddCard(
                  controller: _ctrl,
                  error: _error,
                  onSubmit: _add,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: playersAsync.when(
                    data: (players) => players.isEmpty
                        ? const _EmptyState()
                        : ListView.separated(
                            itemCount: players.length,
                            padding: const EdgeInsets.only(top: 4, bottom: 8),
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => _PlayerTile(
                              player: players[i],
                              onRemove: () => ref
                                  .read(playersProvider.notifier)
                                  .removePlayer(players[i].id!),
                            ),
                          ),
                    error: (e, _) => Center(child: Text('Erreur : $e')),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () =>
                        _continue(playersAsync.value ?? const []),
                    child: Text(
                      widget.fromGame ? 'RETOUR AU SALON' : 'POURSUIVRE',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddCard extends StatelessWidget {
  const _AddCard({
    required this.controller,
    required this.error,
    required this.onSubmit,
  });
  final TextEditingController controller;
  final String? error;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.glassFill,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: AppColors.glassBorder, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inviter',
            style: AppTheme.serif(
              size: 22,
              weight: FontWeight.w300,
              letterSpacing: 2.5,
              color: AppColors.goldHighlight,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Glissez un prénom dans le carnet',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => onSubmit(),
                  style: AppTheme.serif(
                    size: 18,
                    weight: FontWeight.w400,
                    style: FontStyle.normal,
                    letterSpacing: 0.5,
                    color: AppColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Un prénom…',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 52,
                width: 52,
                child: FilledButton(
                  onPressed: onSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.goldPrimary,
                    foregroundColor: AppColors.bgBase,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Icon(Icons.add, size: 22),
                ),
              ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(
              error!,
              style: const TextStyle(
                color: AppColors.bloodRed,
                fontSize: 13,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({required this.player, required this.onRemove});
  final Player player;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('player-${player.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        Haptics.medium();
        onRemove();
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.bloodRed.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: const Icon(
          Icons.close,
          color: AppColors.textPrimary,
          size: 20,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        decoration: BoxDecoration(
          color: AppColors.glassFill,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: AppColors.glassBorder, width: 0.7),
        ),
        child: Row(
          children: [
            _Monogram(name: player.name),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                player.name,
                style: AppTheme.serif(
                  size: 18,
                  weight: FontWeight.w400,
                  style: FontStyle.normal,
                  letterSpacing: 1,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(
                Icons.remove,
                size: 18,
                color: AppColors.textMuted,
              ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.transparent,
                side: BorderSide.none,
              ),
            ),
          ],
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
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.bgBase.withValues(alpha: 0.5),
        border: Border.all(
          color: AppColors.goldPrimary.withValues(alpha: 0.55),
          width: 0.8,
        ),
      ),
      child: Text(
        initial,
        style: AppTheme.serif(
          size: 20,
          weight: FontWeight.w400,
          color: AppColors.goldHighlight,
          letterSpacing: 0,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '◊',
            style: AppTheme.serif(
              size: 32,
              weight: FontWeight.w300,
              color: AppColors.goldHighlight,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Le carnet est encore vierge',
            style: AppTheme.serif(
              size: 18,
              weight: FontWeight.w300,
              color: AppColors.textPrimary,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Confiez-lui deux prénoms au moins.',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
