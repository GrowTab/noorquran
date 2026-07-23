import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/surah_meta.dart';
import '../../domain/entities/memorization_plan.dart';
import '../providers/hifz_providers.dart';

/// Bottom sheet to create a new Memorization Plan: pick a Surah, an Ayah
/// range within it, and a daily Ayah target.
class CreatePlanSheet extends ConsumerStatefulWidget {
  const CreatePlanSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => const CreatePlanSheet());
  }

  @override
  ConsumerState<CreatePlanSheet> createState() => _CreatePlanSheetState();
}

class _CreatePlanSheetState extends ConsumerState<CreatePlanSheet> {
  SurahMeta _selectedSurah = kSurahMetaTable.first;
  late final TextEditingController _startController = TextEditingController(text: '1');
  late final TextEditingController _endController = TextEditingController(text: '${_selectedSurah.ayahCount}');
  final TextEditingController _dailyTargetController = TextEditingController(text: '5');

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    _dailyTargetController.dispose();
    super.dispose();
  }

  void _create() {
    final start = int.tryParse(_startController.text) ?? 1;
    final end = int.tryParse(_endController.text) ?? _selectedSurah.ayahCount;
    final dailyTarget = int.tryParse(_dailyTargetController.text) ?? 5;
    if (start < 1 || end > _selectedSurah.ayahCount || start > end) return;

    ref.read(memorizationPlansProvider.notifier).create(
          MemorizationPlan(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            surahNumber: _selectedSurah.number,
            surahNameEnglish: _selectedSurah.nameEnglish,
            startAyah: start,
            endAyah: end,
            dailyTargetAyahs: dailyTarget,
            createdAt: DateTime.now(),
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New Memorization Plan', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          DropdownButtonFormField<SurahMeta>(
            initialValue: _selectedSurah,
            decoration: const InputDecoration(labelText: 'Surah', border: OutlineInputBorder()),
            items: [
              for (final surah in kSurahMetaTable)
                DropdownMenuItem(value: surah, child: Text('${surah.number}. ${surah.nameEnglish}')),
            ],
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _selectedSurah = value;
                _startController.text = '1';
                _endController.text = '${value.ayahCount}';
              });
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _startController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Start Ayah', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _endController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'End Ayah', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _dailyTargetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Daily Ayah target', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: _create, child: const Text('Create Plan'))),
        ],
      ),
    );
  }
}
