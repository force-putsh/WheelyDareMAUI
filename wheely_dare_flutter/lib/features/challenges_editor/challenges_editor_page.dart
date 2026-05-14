import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/enums.dart';
import '../../data/models/challenge.dart';
import '../../providers/challenges_provider.dart';

class ChallengesEditorPage extends ConsumerStatefulWidget {
  const ChallengesEditorPage({super.key});

  @override
  ConsumerState<ChallengesEditorPage> createState() => _ChallengesEditorPageState();
}

class _ChallengesEditorPageState extends ConsumerState<ChallengesEditorPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _importJson() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) return;
    final file = File(result.files.single.path!);
    try {
      final data = jsonDecode(await file.readAsString()) as List<dynamic>;
      int count = 0;
      for (final entry in data) {
        final c = Challenge.fromJson(entry as Map<String, dynamic>);
        await ref.read(challengesProvider.notifier).add(c);
        count++;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$count défis importés.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Import impossible: $e')),
      );
    }
  }

  Future<void> _exportJson(List<Challenge> challenges) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/wheelydare_export.json');
    final content = jsonEncode(challenges.map((c) => c.toJson()).toList());
    await file.writeAsString(content);
    await Share.shareXFiles([XFile(file.path)], text: 'Mes défis WheelyDare');
  }

  Future<void> _editOrCreate({Challenge? challenge}) async {
    final result = await showDialog<Challenge>(
      context: context,
      builder: (_) => _ChallengeForm(initial: challenge),
    );
    if (result == null) return;
    if (challenge == null) {
      await ref.read(challengesProvider.notifier).add(result);
    } else {
      await ref.read(challengesProvider.notifier).updateChallenge(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(challengesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Éditeur de défis'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Vérité'),
            Tab(text: 'Action'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Importer JSON',
            onPressed: _importJson,
            icon: const Icon(Icons.file_download_outlined),
          ),
          IconButton(
            tooltip: 'Exporter mes défis',
            onPressed: () {
              final list = (async.value ?? const <Challenge>[])
                  .where((c) => c.isCustom)
                  .toList();
              if (list.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Aucun défi personnalisé à exporter.')),
                );
                return;
              }
              _exportJson(list);
            },
            icon: const Icon(Icons.file_upload_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editOrCreate(),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau défi'),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erreur: $e')),
        data: (list) => TabBarView(
          controller: _tab,
          children: [
            _buildList(list.where((c) => c.type == ChallengeType.truth).toList()),
            _buildList(list.where((c) => c.type == ChallengeType.dare).toList()),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<Challenge> list) {
    if (list.isEmpty) {
      return const Center(
        child: Text('Aucun défi', style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final c = list[i];
        return Dismissible(
          key: ValueKey('challenge-${c.id}'),
          direction: c.isCustom
              ? DismissDirection.endToStart
              : DismissDirection.none,
          onDismissed: (_) async {
            await ref.read(challengesProvider.notifier).remove(c.id!);
          },
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: AppColors.hard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          child: Card(
            child: ListTile(
              onTap: c.isCustom ? () => _editOrCreate(challenge: c) : null,
              title: Text(c.text, style: const TextStyle(fontSize: 15)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(
                  spacing: 6,
                  children: [
                    _tag('${c.category.ornament}  ${c.category.label}'),
                    _tag(c.difficulty.label),
                    if (c.isCustom) _tag('Perso'),
                  ],
                ),
              ),
              trailing: c.isCustom
                  ? const Icon(Icons.edit, color: AppColors.textSecondary)
                  : const Icon(Icons.lock_outline, color: AppColors.textDisabled),
            ),
          ),
        );
      },
    );
  }

  Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.elevated,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: const TextStyle(fontSize: 11)),
      );
}

class _ChallengeForm extends StatefulWidget {
  const _ChallengeForm({this.initial});
  final Challenge? initial;

  @override
  State<_ChallengeForm> createState() => _ChallengeFormState();
}

class _ChallengeFormState extends State<_ChallengeForm> {
  late final TextEditingController _text =
      TextEditingController(text: widget.initial?.text ?? '');
  late ChallengeType _type = widget.initial?.type ?? ChallengeType.truth;
  late ChallengeDifficulty _difficulty =
      widget.initial?.difficulty ?? ChallengeDifficulty.medium;
  late ChallengeCategory _category =
      widget.initial?.category ?? ChallengeCategory.soft;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (_text.text.trim().isEmpty) return;
    final result = (widget.initial ??
            Challenge(
              type: _type,
              difficulty: _difficulty,
              category: _category,
              text: _text.text.trim(),
              isCustom: true,
              createdAt: DateTime.now(),
            ))
        .copyWith(
      type: _type,
      difficulty: _difficulty,
      category: _category,
      text: _text.text.trim(),
      isCustom: true,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Nouveau défi' : 'Modifier le défi'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<ChallengeType>(
              segments: const [
                ButtonSegment(value: ChallengeType.truth, label: Text('Vérité')),
                ButtonSegment(value: ChallengeType.dare, label: Text('Action')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<ChallengeDifficulty>(
              initialValue: _difficulty,
              decoration: const InputDecoration(labelText: 'Difficulté'),
              items: ChallengeDifficulty.values
                  .map(
                    (d) => DropdownMenuItem(value: d, child: Text(d.label)),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _difficulty = v!),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<ChallengeCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Catégorie'),
              items: ChallengeCategory.values
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text('${c.ornament}  ${c.label}'),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _text,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Texte du défi',
                hintText: "Ex : Imite ton animal préféré pendant 30 secondes",
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _save, child: const Text('Enregistrer')),
      ],
    );
  }
}
