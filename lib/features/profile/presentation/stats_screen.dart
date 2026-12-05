import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../../fittrack/presentation/fittrack_widgets.dart';

/// PRF-06 / PRF-07 Stats: grafik berat badan & menit latihan 7 hari.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  String _kg(double v) => v == v.roundToDouble() ? '${v.round()} Kg' : '${v.toStringAsFixed(1)} Kg';

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return WmScaffold(
      streak: false,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([services.activity, services.auth]),
          builder: (context, _) {
            final a = services.activity;
            final user = services.auth.currentUser;
            final current = a.currentWeight ?? user?.weightKg ?? 0;
            final start = a.startWeight ?? current;
            final change = current - start;
            final goal = user?.effectiveGoalWeight ?? current;
            final minutes = a.last7DaysMinutes;
            return ListView(
              padding: const EdgeInsets.only(bottom: 40),
              children: [
                const ScreenHeader(title: 'Stats'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(31, 30, 31, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(icon: Icons.speed_rounded, title: 'weight'),
                      const SizedBox(height: 12),
                      WeightChart(values: a.weights.map((w) => w.kg).toList(), height: 166),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Figure(label: 'Current', value: _kg(current)),
                          _Figure(
                            label: 'Change',
                            value: '${change > 0 ? '+' : ''}${_kg(change)}',
                          ),
                          _Figure(label: 'Goals', value: _kg(goal)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _logWeight(context, current),
                          icon: const Icon(Icons.add_rounded, color: AppColors.button, size: 18),
                          label: Text('Catat berat hari ini', style: AppText.m(11, color: AppColors.button)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _SectionTitle(icon: Icons.bolt_rounded, title: 'Workout'),
                      const SizedBox(height: 12),
                      _WorkoutBars(minutes: minutes),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _logWeight(BuildContext context, double current) async {
    final services = AppScope.of(context);
    final controller = TextEditingController(text: current.toStringAsFixed(1));
    String? error;
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Berat hari ini'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppText.i(15),
            decoration: InputDecoration(suffixText: 'kg', errorText: error),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            TextButton(
              onPressed: () {
                final v = double.tryParse(controller.text.replaceAll(',', '.'));
                if (v == null || v < 25 || v > 300) {
                  setLocal(() => error = 'Masukkan 25–300 kg');
                  return;
                }
                Navigator.pop(ctx, v);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (value == null) return;
    await services.activity.addWeight(value);
    await services.auth.updateProfile((p) => p.weightKg = value);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: AppColors.button, borderRadius: BorderRadius.circular(6)),
          child: Icon(icon, size: 18, color: Colors.black),
        ),
        const SizedBox(width: 16),
        Text(title, style: AppText.m(20, weight: FontWeight.w700)),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.m(11, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        Text(value, style: AppText.m(17, weight: FontWeight.w700)),
      ],
    );
  }
}

class _WorkoutBars extends StatelessWidget {
  const _WorkoutBars({required this.minutes});

  final List<int> minutes;

  static const List<String> _labels = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

  @override
  Widget build(BuildContext context) {
    final maxV = math.max(1, minutes.fold<int>(0, math.max));
    final today = DateTime.now();
    return Container(
      height: 166,
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2C2C2E)),
      ),
      child: minutes.every((m) => m == 0)
          ? Center(
              child: Text(
                'Belum ada latihan 7 hari terakhir.',
                style: AppText.i(12, color: AppColors.textMuted),
              ),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < minutes.length; i++)
                  Expanded(
                    child: Semantics(
                      label: '${minutes[i]} menit',
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 100 * minutes[i] / maxV + (minutes[i] > 0 ? 4 : 2),
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [AppColors.button, Color(0xFFFFE9A6)],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _labels[today.subtract(Duration(days: 6 - i)).weekday % 7],
                            style: AppText.i(9, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
