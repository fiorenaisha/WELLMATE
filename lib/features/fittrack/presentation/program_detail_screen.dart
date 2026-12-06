import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/workout_catalog.dart';
import 'fittrack_widgets.dart';
import 'workout_player_screen.dart';

/// Detail program (FTR-03 s.d. FTR-08):
/// durasi, Fitness Tools (bottom sheet), toggle warmup, Exercise List, Start.
class ProgramDetailScreen extends StatefulWidget {
  const ProgramDetailScreen({super.key, required this.program, this.presetTools = const []});

  final WorkoutProgram program;
  final List<String> presetTools;

  @override
  State<ProgramDetailScreen> createState() => _ProgramDetailScreenState();
}

class _ProgramDetailScreenState extends State<ProgramDetailScreen> {
  bool _warmup = false;
  late final Set<String> _tools = widget.presetTools.toSet();

  Future<void> _openTools() async {
    final packs = AppScope.of(context).activity.packs;
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _FitnessToolsSheet(packs: packs, selected: Set<String>.from(_tools)),
    );
    if (result != null && mounted) {
      setState(() {
        _tools
          ..clear()
          ..addAll(result);
      });
    }
  }

  String get _toolsLabel {
    if (_tools.isEmpty) return 'None';
    if (_tools.length == 1) return _tools.first;
    return '${_tools.length} tools';
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.program;
    final groups = p.groupsWith(warmup: _warmup);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 120),
            children: [
              HeroHeader(
                image: p.hero,
                height: 250,
                imageWidth: 272,
                imageOpacity: 0.6,
                child: Column(
                  children: [
                    Text(p.name, style: AppText.m(24, weight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 50),
                      child: Text(
                        p.description,
                        textAlign: TextAlign.center,
                        style: AppText.m(12, color: AppColors.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    StatChips(
                      left: '${p.caloriesWith(warmup: _warmup)} calories',
                      right: '${p.minutesWith(warmup: _warmup)} minutes',
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 21),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.timer_outlined,
                        label: 'Duration',
                        trailing: Text(
                          '${p.minutesWith(warmup: _warmup)} min',
                          style: AppText.m(11, color: AppColors.textSecondary),
                        ),
                      ),
                      _InfoRow(
                        icon: Icons.fitness_center_rounded,
                        label: 'Fitness Tools',
                        onTap: _openTools,
                        trailing: Text(_toolsLabel, style: AppText.m(11, color: AppColors.textSecondary)),
                      ),
                      _InfoRow(
                        icon: Icons.directions_run_rounded,
                        label: 'Start with a warmup',
                        last: true,
                        trailing: WmSwitch(
                          value: _warmup,
                          label: 'Start with a warmup',
                          onChanged: (v) => setState(() => _warmup = v),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(21, 26, 21, 6),
                child: Text('Exercise List', style: AppText.m(25, weight: FontWeight.w700)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 21),
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: ExerciseList(groups: groups),
                ),
              ),
            ],
          ),
          Positioned(
            left: 21,
            right: 21,
            bottom: 24 + MediaQuery.of(context).padding.bottom,
            child: PrimaryButton(
              label: 'Start',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => WorkoutPlayerScreen(program: p, warmup: _warmup),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.trailing,
    this.onTap,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: last ? null : const Border(bottom: BorderSide(color: Color(0xFF2C2C2E))),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 18),
            Expanded(child: Text(label, style: AppText.m(11, weight: FontWeight.w600))),
            trailing,
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet "Fitness Tools" (FTR-05 / FTR-06). Isinya alat yang
/// dimiliki pengguna (Profile > Exercise Packs).
class _FitnessToolsSheet extends StatefulWidget {
  const _FitnessToolsSheet({required this.packs, required this.selected});

  final List<String> packs;
  final Set<String> selected;

  @override
  State<_FitnessToolsSheet> createState() => _FitnessToolsSheetState();
}

class _FitnessToolsSheetState extends State<_FitnessToolsSheet> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Fitness Tools', style: AppText.m(20, weight: FontWeight.w700, color: Colors.black)),
            const SizedBox(height: 14),
            if (widget.packs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Belum ada alat. Tambahkan di Profile > Exercise Packs.',
                  style: AppText.i(13, color: Colors.black54),
                ),
              ),
            for (final tool in widget.packs)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    const Icon(Icons.fitness_center_rounded, color: Colors.black, size: 20),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(tool, style: AppText.m(13, weight: FontWeight.w600, color: Colors.black)),
                    ),
                    _BlackSwitch(
                      value: widget.selected.contains(tool),
                      onChanged: (v) => setState(() {
                        if (v) {
                          widget.selected.add(tool);
                        } else {
                          widget.selected.remove(tool);
                        }
                      }),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 38,
              child: Material(
                color: Colors.black,
                shape: const StadiumBorder(),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => Navigator.of(context).pop(widget.selected),
                  child: Center(
                    child: Text('Done', style: AppText.m(12, weight: FontWeight.w700)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Toggle di sheet putih: abu gelap saat mati, kuning saat aktif.
class _BlackSwitch extends StatelessWidget {
  const _BlackSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 46,
          height: 24,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: value ? AppColors.button : const Color(0xFF3A3A3A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 160),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }
}
