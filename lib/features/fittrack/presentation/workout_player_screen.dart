import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/workout_catalog.dart';
import 'workout_completed_screen.dart';

enum _Phase { ready, work, rest }

class _Step {
  _Step.exercise(this.exercise, this.exerciseIndex) : isRest = false;
  _Step.rest(this.exercise, this.exerciseIndex) : isRest = true;

  /// Untuk langkah istirahat: gerakan berikutnya.
  final Exercise exercise;
  final int exerciseIndex;
  final bool isRest;
}

/// Player latihan (FTR-09 s.d. FTR-16):
/// Get Ready → hitung mundur gerakan → Rest → ... → Workout Completed.
class WorkoutPlayerScreen extends StatefulWidget {
  const WorkoutPlayerScreen({super.key, required this.program, required this.warmup});

  final WorkoutProgram program;
  final bool warmup;

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  static const int _readySeconds = 5;

  late final List<_Step> _steps;
  late final int _exerciseCount;
  int _stepIndex = 0;
  _Phase _phase = _Phase.ready;
  int _remaining = _readySeconds;
  int _phaseTotal = _readySeconds;
  bool _paused = false;
  bool _confirmExit = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final steps = <_Step>[];
    var index = 0;
    final groups = widget.program.groupsWith(warmup: widget.warmup);
    for (var g = 0; g < groups.length; g++) {
      for (var e = 0; e < groups[g].length; e++) {
        if (g > 0 && e == 0) steps.add(_Step.rest(groups[g][e], index));
        steps.add(_Step.exercise(groups[g][e], index));
        index++;
      }
    }
    _steps = steps;
    _exerciseCount = index;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  _Step get _step => _steps[_stepIndex];

  void _tick() {
    if (_paused || _confirmExit || !mounted) return;
    setState(() => _remaining--);
    if (_remaining > 0 && _remaining <= 3) _beep();
    if (_remaining <= 0) _advance();
  }

  void _beep() {
    final sound = AppScope.of(context).activity.exerciseSound;
    if (sound) SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();
  }

  void _advance() {
    if (_phase == _Phase.ready) {
      _startPhase(_Phase.work, _step.exercise.seconds);
      return;
    }
    if (_stepIndex >= _steps.length - 1) {
      _finish();
      return;
    }
    setState(() => _stepIndex++);
    if (_step.isRest) {
      _startPhase(_Phase.rest, WorkoutCatalog.restSeconds);
    } else {
      _startPhase(_Phase.ready, _readySeconds);
    }
  }

  void _startPhase(_Phase phase, int seconds) {
    setState(() {
      _phase = phase;
      _remaining = seconds;
      _phaseTotal = seconds;
    });
  }

  void _skip() {
    if (_confirmExit) return;
    if (_phase == _Phase.ready) {
      _startPhase(_Phase.work, _step.exercise.seconds);
    } else {
      _advance();
    }
  }

  void _finish() {
    _timer?.cancel();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => WorkoutCompletedScreen(program: widget.program, warmup: widget.warmup),
      ),
    );
  }

  int get _currentExerciseIndex => _step.exerciseIndex;

  @override
  Widget build(BuildContext context) {
    final image = WorkoutCatalog.playerImage(_step.exercise, _currentExerciseIndex);
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _confirmExit = !_confirmExit);
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFDADADA),
        body: Stack(
          children: [
            // Latar studio abu-abu.
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF4F4F4), Color(0xFFCBCBCB), Color(0xFFF2F2F2)],
                    stops: [0.15, 0.5, 0.85],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: top + 120,
              child: AspectRatio(
                aspectRatio: 402 / 370,
                child: Image.asset(image, fit: BoxFit.cover),
              ),
            ),
            if (_phase != _Phase.work || _paused)
              const Positioned.fill(child: ColoredBox(color: Color(0x8CE6E6E6))),
            // Garis progres per gerakan.
            Positioned(
              left: 12,
              right: 12,
              top: top + 14,
              child: Row(
                children: [
                  for (var i = 0; i < _exerciseCount; i++)
                    Expanded(
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          color: i < _currentExerciseIndex ||
                                  (i == _currentExerciseIndex && _phase == _Phase.work)
                              ? Colors.black
                              : Colors.white,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              top: top + 36,
              child: WmBackButton(light: true, onPressed: () => setState(() => _confirmExit = true)),
            ),
            // Tengah: Get Ready / Rest / Paused.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  if (_confirmExit) return;
                  setState(() => _paused = !_paused);
                },
                child: Center(child: _centerContent()),
              ),
            ),
            // Bawah: hitung mundur + nama gerakan + tombol lewati.
            Positioned(
              left: 21,
              right: 21,
              bottom: bottom + 32,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '${_phase == _Phase.work ? _remaining : _step.exercise.seconds}',
                              style: AppText.m(54, weight: FontWeight.w700, color: Colors.black),
                            ),
                            const SizedBox(width: 4),
                            Text('s', style: AppText.m(20, weight: FontWeight.w700, color: Colors.black)),
                          ],
                        ),
                        Text(
                          _phase == _Phase.rest ? 'Next: ${_step.exercise.name}' : _step.exercise.name,
                          style: AppText.m(17, weight: FontWeight.w700, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Lewati',
                    child: GestureDetector(
                      onTap: _skip,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(color: Color(0xFF5E5E5E), shape: BoxShape.circle),
                        child: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_confirmExit) _ExitConfirm(
              onCancel: () => setState(() => _confirmExit = false),
              onConfirm: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _centerContent() {
    if (_paused) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.pause_rounded, size: 100, color: Colors.white),
          Text('Paused', style: AppText.m(17, weight: FontWeight.w700, color: Colors.white)),
        ],
      );
    }
    if (_phase == _Phase.work) return null;
    final label = _phase == _Phase.rest ? 'Rest' : 'Get Ready';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size.square(100),
                painter: _CountdownRing(_phaseTotal == 0 ? 0 : _remaining / _phaseTotal),
              ),
              Text('$_remaining', style: AppText.m(26, weight: FontWeight.w700, color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(label, style: AppText.m(17, weight: FontWeight.w700, color: Colors.white)),
      ],
    );
  }
}

class _CountdownRing extends CustomPainter {
  _CountdownRing(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(7);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * fraction.clamp(0.0, 1.0).toDouble(),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 12
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _CountdownRing old) => old.fraction != fraction;
}

/// FTR-16: "Apakah Anda yakin ingin mengakhiri sesi ini?"
class _ExitConfirm extends StatelessWidget {
  const _ExitConfirm({required this.onCancel, required this.onConfirm});

  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final bottom = MediaQuery.of(context).padding.bottom;
    return Positioned.fill(
      child: Container(
        color: const Color(0xF2D0D0D0),
        child: Stack(
          children: [
            Positioned(
              left: 20,
              top: top + 36,
              child: WmBackButton(light: true, onPressed: onCancel),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Text(
                  'Apakah Anda yakin ingin mengakhiri sesi ini?',
                  textAlign: TextAlign.center,
                  style: AppText.m(17, weight: FontWeight.w700, color: Colors.black),
                ),
              ),
            ),
            Positioned(
              left: 50,
              right: 50,
              bottom: bottom + 40,
              child: PrimaryButton(
                label: 'Continue',
                color: Colors.black,
                textColor: Colors.white,
                height: 44,
                onPressed: onConfirm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
