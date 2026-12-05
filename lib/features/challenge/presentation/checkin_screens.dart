import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/challenge_store.dart';
import 'challenge_detail_screen.dart';

/// CHL-03 "Yey!" setelah bergabung.
class JoinSuccessScreen extends StatelessWidget {
  const JoinSuccessScreen({super.key, required this.challengeId});

  final String challengeId;

  @override
  Widget build(BuildContext context) {
    return _SuccessLayout(
      title: 'Yey!',
      subtitle: 'Kamu bergabung di ${ChallengeStore.byId(challengeId).name}',
      buttonLabel: 'Mulai',
      onPressed: () => Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => CheckInDayScreen(challengeId: challengeId)),
      ),
    );
  }
}

/// CHL-05 "Day - N / Target hari ini".
class CheckInDayScreen extends StatelessWidget {
  const CheckInDayScreen({super.key, required this.challengeId});

  final String challengeId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).challenges;
    final c = ChallengeStore.byId(challengeId);
    final day = store.progressOf(c.id)?.nextDay ?? 1;
    final target = c.targetForDay(day);

    void open(bool counter) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => RepInputScreen(challengeId: challengeId, day: day, counterMode: counter),
          ),
        );

    return WmScaffold(
      body: Column(
        children: [
          SizedBox(
            height: 300 + MediaQuery.of(context).padding.top,
            child: Stack(
              children: [
                Positioned(
                  left: 60,
                  right: 20,
                  top: MediaQuery.of(context).padding.top + 10,
                  bottom: 30,
                  child: Image.asset(c.hero, fit: BoxFit.contain),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Colors.black],
                        stops: [0.6, 1],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  top: MediaQuery.of(context).padding.top + 14,
                  child: const WmBackButton(),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Center(child: Text('Day - $day', style: AppText.m(24, weight: FontWeight.w700))),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(33, 22, 33, 0),
            child: Column(
              children: [
                WmCard(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(),
                      Text('Target hari ini', style: AppText.i(18)),
                      const SizedBox(height: 8),
                      Text('$target ${c.unit}', style: AppText.i(13)),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                PrimaryButton(
                  label: 'Mulai Latihan',
                  height: 60,
                  fontSize: 19,
                  onPressed: () => open(true),
                ),
                const SizedBox(height: 14),
                Text('atau', style: AppText.i(16)),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Input ${c.unit}',
                  height: 60,
                  fontSize: 19,
                  onPressed: () => open(false),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// CHL-06 "Day - N / 18 Repetisi / SIMPAN".
///
/// [counterMode] = true: ketuk kotak setiap satu repetisi ("Mulai Latihan").
/// false: ketik jumlah langsung.
class RepInputScreen extends StatefulWidget {
  const RepInputScreen({
    super.key,
    required this.challengeId,
    required this.day,
    required this.counterMode,
  });

  final String challengeId;
  final int day;
  final bool counterMode;

  @override
  State<RepInputScreen> createState() => _RepInputScreenState();
}

class _RepInputScreenState extends State<RepInputScreen> {
  final TextEditingController _controller = TextEditingController();
  int _count = 0;
  bool _saving = false;

  Challenge get _c => ChallengeStore.byId(widget.challengeId);

  int get _value => widget.counterMode ? _count : (int.tryParse(_controller.text) ?? 0);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_value <= 0) return;
    setState(() => _saving = true);
    await AppScope.of(context).challenges.checkIn(widget.challengeId, _value);
    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.popUntil(
      (route) => route.settings.name == ChallengeDetailScreen.routeName || route.isFirst,
    );
    nav.push(
      MaterialPageRoute<void>(builder: (_) => CheckInSuccessScreen(challengeId: widget.challengeId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: 220,
      height: 145,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: widget.counterMode
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$_count', style: AppText.i(30)),
                Text(_c.unit, style: AppText.i(30)),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 140,
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(4),
                    ],
                    style: AppText.i(30),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle: AppText.i(30, color: AppColors.textMuted),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isCollapsed: true,
                    ),
                  ),
                ),
                Text(_c.unit, style: AppText.i(30)),
              ],
            ),
    );

    return WmScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            children: [
              const Align(alignment: Alignment.centerLeft, child: WmBackButton()),
              const Spacer(),
              Text('Day - ${widget.day}', style: AppText.m(24, weight: FontWeight.w700)),
              const SizedBox(height: 24),
              if (widget.counterMode)
                Semantics(
                  button: true,
                  label: 'Tambah satu ${_c.unit}',
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() => _count++);
                    },
                    child: box,
                  ),
                )
              else
                box,
              if (widget.counterMode) ...[
                const SizedBox(height: 14),
                Text(
                  'Ketuk kotak setiap menyelesaikan 1 ${_c.unit.toLowerCase()}',
                  style: AppText.i(12, color: AppColors.textMuted),
                ),
                TextButton(
                  onPressed: _count == 0 ? null : () => setState(() => _count--),
                  child: Text('Kurangi 1', style: AppText.i(13, color: AppColors.button)),
                ),
              ],
              const Spacer(flex: 2),
              PrimaryButton(label: 'SIMPAN', loading: _saving, onPressed: _value > 0 ? _save : null),
            ],
          ),
        ),
      ),
    );
  }
}

/// CHL-07 "Check-in Succed".
class CheckInSuccessScreen extends StatelessWidget {
  const CheckInSuccessScreen({super.key, required this.challengeId});

  final String challengeId;

  @override
  Widget build(BuildContext context) {
    return _SuccessLayout(
      title: 'Check-in Succed',
      buttonLabel: 'see progress',
      onPressed: () => Navigator.of(context).pop(),
    );
  }
}

class _SuccessLayout extends StatelessWidget {
  const _SuccessLayout({
    required this.title,
    required this.buttonLabel,
    required this.onPressed,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            children: [
              const Align(alignment: Alignment.centerLeft, child: WmBackButton()),
              const Spacer(),
              const SuccessCheck(size: 150),
              const SizedBox(height: 24),
              Text(title, style: AppText.m(22, weight: FontWeight.w700)),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(subtitle!, textAlign: TextAlign.center, style: AppText.i(13, color: AppColors.textMuted)),
              ],
              const Spacer(flex: 2),
              PrimaryButton(label: buttonLabel, onPressed: onPressed),
            ],
          ),
        ),
      ),
    );
  }
}
