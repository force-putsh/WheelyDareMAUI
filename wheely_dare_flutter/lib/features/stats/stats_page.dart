import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/game_event.dart';
import '../../providers/database_provider.dart';

final _statsProvider = FutureProvider.autoDispose<List<PlayerStats>>(
  (ref) => ref.read(statsRepositoryProvider).getAllPlayerStats(),
);

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(_statsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        actions: [
          IconButton(
            tooltip: 'Réinitialiser',
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Réinitialiser les statistiques ?'),
                  content: const Text(
                    'Tous les évènements de jeu enregistrés seront supprimés. Les joueurs et défis sont préservés.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Annuler'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Réinitialiser'),
                    ),
                  ],
                ),
              );
              if (ok ?? false) {
                await ref.read(statsRepositoryProvider).reset();
                ref.invalidate(_statsProvider);
              }
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (stats) {
          if (stats.isEmpty || stats.every((s) => s.totalTurns == 0)) {
            return const Center(
              child: Text(
                'Aucune partie enregistrée pour le moment.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }
          final played = stats.where((s) => s.totalTurns > 0).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SizedBox(
                height: 220,
                child: _TurnsChart(stats: played),
              ),
              const SizedBox(height: 12),
              ...played.map((s) => _StatsTile(stats: s)),
            ],
          );
        },
      ),
    );
  }
}

class _StatsTile extends StatelessWidget {
  const _StatsTile({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  stats.playerName,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.dare,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(stats.completionRate * 100).round()}% réussis',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                _Chip('Tours', '${stats.totalTurns}', AppColors.truth),
                _Chip('Réussis', '${stats.completed}', AppColors.easy),
                _Chip('Passés', '${stats.skipped}', AppColors.partyCategory),
                _Chip('Refusés', '${stats.refused}', AppColors.hard),
                _Chip('Vérités', '${stats.truthCount}', AppColors.truthLight),
                _Chip('Actions', '${stats.dareCount}', AppColors.dareLight),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.value, this.color);
  final String label;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(10),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$value ',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextSpan(
              text: label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TurnsChart extends StatelessWidget {
  const _TurnsChart({required this.stats});
  final List<PlayerStats> stats;

  @override
  Widget build(BuildContext context) {
    final maxY = (stats.map((s) => s.totalTurns).fold<int>(0, (a, b) => a > b ? a : b)) + 2;
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY.toDouble(),
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 28),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, _) {
                final i = value.toInt();
                if (i < 0 || i >= stats.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    stats[i].playerName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (int i = 0; i < stats.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: stats[i].totalTurns.toDouble(),
                  color:
                      AppColors.wheelPalette[i % AppColors.wheelPalette.length],
                  width: 18,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
