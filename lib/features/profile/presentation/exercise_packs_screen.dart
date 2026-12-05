import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../../fittrack/data/workout_catalog.dart';

/// PRF-03 Exercise Packs. Alat di sini muncul di sheet "Fitness Tools".
class ExercisePacksScreen extends StatelessWidget {
  const ExercisePacksScreen({super.key});

  IconData _icon(String name) {
    switch (name) {
      case 'Barbell':
        return Icons.sports_gymnastics_rounded;
      case 'Chair':
        return Icons.chair_alt_rounded;
      default:
        return Icons.fitness_center_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activity = AppScope.of(context).activity;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: activity,
        builder: (context, _) {
          final packs = activity.packs;
          final missing = WorkoutCatalog.equipment.where((e) => !packs.contains(e)).toList();
          return ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              SizedBox(
                height: 300,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(Assets.packsHeader, fit: BoxFit.cover),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Colors.black],
                          stops: [0.45, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      top: MediaQuery.of(context).padding.top + 14,
                      child: const WmBackButton(light: true),
                    ),
                    Positioned(
                      left: 30,
                      bottom: 14,
                      child: Text('Exercise Packs', style: AppText.m(30, weight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: packs.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(22),
                          child: Text(
                            'Belum ada alat. Tambahkan alat yang kamu punya di bawah.',
                            style: AppText.i(13, color: AppColors.textMuted),
                          ),
                        )
                      : Column(
                          children: [
                            for (var i = 0; i < packs.length; i++)
                              Container(
                                height: 60,
                                padding: const EdgeInsets.only(left: 22, right: 8),
                                decoration: BoxDecoration(
                                  border: i == packs.length - 1
                                      ? null
                                      : const Border(bottom: BorderSide(color: Color(0xFF262626))),
                                ),
                                child: Row(
                                  children: [
                                    Icon(_icon(packs[i]), color: AppColors.button, size: 22),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Text(packs[i], style: AppText.m(13, weight: FontWeight.w600)),
                                    ),
                                    IconButton(
                                      tooltip: 'Hapus ${packs[i]}',
                                      onPressed: () {
                                        final name = packs[i];
                                        activity.removePack(name);
                                        ScaffoldMessenger.of(context)
                                          ..hideCurrentSnackBar()
                                          ..showSnackBar(
                                            SnackBar(
                                              content: Text('$name dihapus dari Exercise Packs.'),
                                              action: SnackBarAction(
                                                label: 'Urungkan',
                                                textColor: AppColors.button,
                                                onPressed: () => activity.addPack(name),
                                              ),
                                            ),
                                          );
                                      },
                                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                ),
              ),
              if (missing.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(30, 24, 30, 10),
                  child: Text('Tambahkan alat', style: AppText.m(14, weight: FontWeight.w600, color: AppColors.textMuted)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in missing)
                        ActionChip(
                          avatar: const Icon(Icons.add_rounded, size: 16, color: Colors.black),
                          label: Text(m, style: AppText.m(11, weight: FontWeight.w600, color: Colors.black)),
                          backgroundColor: AppColors.button,
                          side: BorderSide.none,
                          onPressed: () => activity.addPack(m),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
