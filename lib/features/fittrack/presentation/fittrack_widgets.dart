import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/workout_catalog.dart';

/// Grafik berat badan (FitTrack "Weight" & Stats "weight").
/// Kurva halus emas dengan area gradasi dan titik data.
class WeightChart extends StatelessWidget {
  const WeightChart({super.key, required this.values, this.height = 166});

  final List<double> values;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 14),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2C2C2E)),
      ),
      child: values.length < 2
          ? Center(
              child: Text(
                values.isEmpty
                    ? 'Belum ada data berat badan.'
                    : 'Catat berat badan lagi besok untuk melihat grafik.',
                textAlign: TextAlign.center,
                style: AppText.i(12, color: AppColors.textMuted),
              ),
            )
          : CustomPaint(size: Size.infinite, painter: _WeightPainter(values)),
    );
  }
}

class _WeightPainter extends CustomPainter {
  _WeightPainter(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final range = (maxV - minV).abs() < 0.5 ? 1.0 : (maxV - minV);
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height * (0.1 + 0.8 * (1 - (values[i] - minV) / range));
      points.add(Offset(x, y));
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final mid = (p0.dx + p1.dx) / 2;
      path.cubicTo(mid, p0.dy, mid, p1.dy, p1.dx, p1.dy);
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8A6A00), Color(0xFF5C4A1A), Color(0xFF8E8A7A)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = AppColors.button,
    );
    final dot = Paint()..color = const Color(0xFFFFF2B2);
    for (final p in points) {
      canvas.drawCircle(p, 2.4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightPainter old) => old.values != values;
}

/// Baris gerakan di Exercise List (kotak foto 52×52 + nama + chip durasi).
class ExerciseRow extends StatelessWidget {
  const ExerciseRow({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 52,
              height: 52,
              child: exercise.image == null
                  ? const ColoredBox(color: AppColors.placeholder)
                  : Image.asset(exercise.image!, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(exercise.name, style: AppText.m(17, weight: FontWeight.w500)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: const Color(0xFF4A4A4C)),
                  ),
                  child: Text('${exercise.seconds} s', style: AppText.m(10)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pemisah "Rest: 30 s".
class RestDivider extends StatelessWidget {
  const RestDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 26),
      child: Row(
        children: [
          const Spacer(),
          Container(width: 50, height: 1, color: const Color(0xFF8E8E93)),
          const SizedBox(width: 18),
          Text(
            'Rest: ${WorkoutCatalog.restSeconds} s',
            style: AppText.m(17, weight: FontWeight.w500, color: AppColors.textMuted),
          ),
          const SizedBox(width: 18),
          Container(width: 50, height: 1, color: const Color(0xFF8E8E93)),
          const Spacer(),
        ],
      ),
    );
  }
}

/// Daftar gerakan lengkap dengan pemisah istirahat.
class ExerciseList extends StatelessWidget {
  const ExerciseList({super.key, required this.groups});

  final List<List<Exercise>> groups;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var g = 0; g < groups.length; g++) {
      if (g > 0) children.add(const RestDivider());
      for (final e in groups[g]) {
        children.add(ExerciseRow(exercise: e));
      }
    }
    return Column(children: children);
  }
}

/// Chip kalori & menit di header program/challenge.
class StatChips extends StatelessWidget {
  const StatChips({super.key, required this.left, required this.right});

  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, Color color, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(text, style: AppText.m(10, weight: FontWeight.w600)),
          ],
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        item(Icons.local_fire_department_outlined, const Color(0xFFFF7A1A), left),
        const SizedBox(width: 26),
        item(Icons.schedule_rounded, const Color(0xFF3D6BFF), right),
      ],
    );
  }
}

/// Header gambar besar dengan tombol kembali (Strength, Challenge, Program).
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    super.key,
    required this.image,
    this.height = 300,
    this.imageWidth,
    this.alignment = Alignment.topCenter,
    this.imageOpacity = 0.85,
    this.child,
  });

  final String image;
  final double height;
  final double? imageWidth;
  final Alignment alignment;
  final double imageOpacity;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: height + top,
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: alignment,
              child: Opacity(
                opacity: imageOpacity,
                child: Image.asset(image, width: imageWidth, fit: BoxFit.contain),
              ),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x66000000), Color(0x00000000), Color(0xCC000000), Colors.black],
                  stops: [0, 0.3, 0.75, 1],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: GoldStreak()),
          Positioned(left: 20, top: top + 14, child: const WmBackButton()),
          if (child != null) Positioned(left: 0, right: 0, bottom: 0, child: child!),
        ],
      ),
    );
  }
}

/// Kartu kategori di layar Fit Track (Strength / Cardio / Challange).
class CategoryCard extends StatelessWidget {
  const CategoryCard({super.key, required this.title, required this.image, required this.onTap});

  final String title;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 115,
            child: Stack(
              children: [
                Positioned(
                  right: 10,
                  top: 4,
                  bottom: 0,
                  width: 150,
                  child: Image.asset(image, fit: BoxFit.contain, alignment: Alignment.bottomCenter),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 36),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(title, style: AppText.m(15, weight: FontWeight.w700)),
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
