import 'package:flutter/material.dart';

import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../data/workout_catalog.dart';
import 'fittrack_widgets.dart';
import 'program_detail_screen.dart';

/// FTR-02 "Strength". Cardio memakai layout yang sama (tidak ada di Figma).
class CategoryListScreen extends StatelessWidget {
  const CategoryListScreen({super.key, required this.category});

  /// 'strength' atau 'cardio'.
  final String category;

  @override
  Widget build(BuildContext context) {
    final programs = WorkoutCatalog.byCategory(category);
    final featured = programs.firstWhere((p) => p.section.isEmpty, orElse: () => programs.first);
    final sections = <String, List<WorkoutProgram>>{};
    for (final p in programs.where((p) => p.section.isNotEmpty)) {
      sections.putIfAbsent(p.section, () => []).add(p);
    }
    final isStrength = category == 'strength';
    final title = isStrength ? 'Strength' : 'Cardio';
    final description = isStrength
        ? 'Improve strength and endurance. Choose a muscle group you want to targer and see result shortly!'
        : 'Boost your stamina and burn calories. Choose a session that fits your level!';

    final entries = sections.entries.toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          HeroHeader(
            image: isStrength ? Assets.strengthHeader : Assets.catCardio,
            height: 190,
            imageOpacity: 0.55,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(21, 0, 21, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.m(30, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(description, style: AppText.m(12, color: AppColors.textSecondary, height: 1.35)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(21, 14, 21, 0),
            child: _ProgramTile(program: featured, large: true),
          ),
          for (var i = 0; i < entries.length; i++) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(21, 22, 21, 10),
              child: Text(entries[i].key, style: AppText.m(20, weight: FontWeight.w600)),
            ),
            for (final p in entries[i].value)
              Padding(
                padding: const EdgeInsets.fromLTRB(21, 0, 21, 10),
                child: _ProgramTile(program: p),
              ),
            if (i == 0) const _DumbbellBanner(),
          ],
        ],
      ),
    );
  }
}

class _ProgramTile extends StatelessWidget {
  const _ProgramTile({required this.program, this.large = false});

  final WorkoutProgram program;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ProgramDetailScreen(program: program)),
        ),
        child: SizedBox(
          height: 115,
          child: Row(
            children: [
              const SizedBox(width: 10),
              Image.asset(program.thumb, width: large ? 104 : 103, height: 104, fit: BoxFit.cover),
              const SizedBox(width: 14),
              Expanded(
                child: Text(program.name, style: AppText.m(15, weight: FontWeight.w700)),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner "Only with One Dumbbell / How to Perfect Your Work".
class _DumbbellBanner extends StatelessWidget {
  const _DumbbellBanner();

  @override
  Widget build(BuildContext context) {
    final program = WorkoutCatalog.byId('chest-arms');
    Widget card() => GestureDetector(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProgramDetailScreen(program: program, presetTools: const ['Dumbbell']),
            ),
          ),
          child: Container(
            width: 325,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.button, Color(0xFFFFF1B8)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(Assets.bannerDumbbell, width: 133),
                ),
                const SizedBox(height: 16),
                Text(
                  'Only with One\nDumbbell',
                  textAlign: TextAlign.center,
                  style: AppText.m(28, weight: FontWeight.w700, color: Colors.black, height: 1.15),
                ),
                const SizedBox(height: 12),
                Text('How to Perfect Your Work', style: AppText.m(10, color: Colors.black)),
              ],
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 6),
      child: SizedBox(
        height: 325,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 21),
          scrollDirection: Axis.horizontal,
          itemCount: 2,
          separatorBuilder: (_, __) => const SizedBox(width: 18),
          itemBuilder: (_, __) => card(),
        ),
      ),
    );
  }
}
