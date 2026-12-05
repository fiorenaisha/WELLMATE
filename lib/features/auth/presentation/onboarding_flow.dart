import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/user_profile.dart';
import 'plan_ready_screen.dart';

/// Kuesioner onboarding (ONB-08 s.d. ONB-34).
///
/// Setiap layar Figma menjadi satu langkah. Layar pilihan tunggal tanpa
/// tombol Continue (Gender, Goal, Komitmen) langsung lanjut setelah dipilih,
/// sama seperti di desain.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

enum _Step {
  gender,
  age,
  height,
  weight,
  goal,
  focus,
  activity,
  smarterChoices,
  motivation,
  healthier,
  place,
  commitment,
  name,
  trainingDays,
  loading,
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final UserProfile _draft = UserProfile(gender: '', goal: '', trainingDays: <int>[]);
  int _index = 0;

  // Nilai sementara untuk layar angka & nama.
  final TextEditingController _age = TextEditingController();
  final TextEditingController _height = TextEditingController();
  final TextEditingController _weight = TextEditingController();
  final TextEditingController _name = TextEditingController();
  String _activity = '';
  String _commitment = '';
  Timer? _advanceTimer;
  bool _isTransitioning = false;
  bool _finishStarted = false;

  static const List<_Step> _steps = _Step.values;

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    _name.dispose();
    super.dispose();
  }

  void _next() {
    if (_isTransitioning || _index >= _steps.length - 1) return;
    FocusScope.of(context).unfocus();
    _moveTo(_index + 1);
  }

  void _back() {
    _advanceTimer?.cancel();
    _advanceTimer = null;
    _isTransitioning = false;
    FocusScope.of(context).unfocus();

    if (_index == 0) {
      Navigator.of(context).maybePop();
      return;
    }

    _moveTo(_index - 1);
  }

  void _moveTo(int nextIndex) {
    if (nextIndex < 0 || nextIndex >= _steps.length) return;

    _advanceTimer?.cancel();
    setState(() => _index = nextIndex);
    _isTransitioning = true;
    _advanceTimer = Timer(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      _advanceTimer = null;
      _isTransitioning = false;
    });

    if (_steps[nextIndex] == _Step.loading) _finish();
  }

  Future<void> _finish() async {
    if (_finishStarted) return;
    _finishStarted = true;
    _draft
      ..age = int.tryParse(_age.text) ?? 20
      ..heightCm = int.tryParse(_height.text) ?? 170
      ..weightKg = double.tryParse(_weight.text) ?? 65
      ..name = _name.text.trim()
      ..activityLevel = _activity.isEmpty ? 'Moderately active' : _activity
      ..commitment = _commitment.isEmpty ? 'At least 3 months' : _commitment;
    if (_draft.gender.isEmpty) _draft.gender = 'Male';
    if (_draft.goal.isEmpty) _draft.goal = 'Gain muscle';
    if (_draft.trainingDays.isEmpty) _draft.trainingDays = [1, 3, 4, 6];
    _draft.birthday = DateTime(DateTime.now().year - _draft.age, 1, 1);
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => PlanReadyScreen(profile: _draft)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_index];
    final showChrome = step != _Step.loading;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: WmScaffold(
        streak: step == _Step.smarterChoices || step == _Step.healthier,
        body: SafeArea(
          child: Column(
            children: [
              if (showChrome)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    children: [
                      WmBackButton(onPressed: _back),
                      const Spacer(),
                      ProgressRing(progress: (_index + 1) / (_steps.length - 1)),
                    ],
                  ),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                  child: SizedBox.expand(
                    key: ValueKey<_Step>(step),
                    child: _buildStep(step),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(_Step s) {
    switch (s) {
      case _Step.gender:
        return _QuestionPage(
          title: "What’s your gender?",
          child: Column(
            children: [
              const SizedBox(height: 40),
              _ImageChoice(
                label: 'Female',
                image: Assets.genderFemale,
                selected: _draft.gender == 'Female',
                onTap: () => _pickAndNext(() => _draft.gender = 'Female'),
              ),
              const SizedBox(height: 22),
              _ImageChoice(
                label: 'Male',
                image: Assets.genderMale,
                selected: _draft.gender == 'Male',
                onTap: () => _pickAndNext(() => _draft.gender = 'Male'),
              ),
              const SizedBox(height: 22),
              _OptionTile(
                label: 'Other',
                height: 70,
                selected: _draft.gender == 'Other',
                onTap: () => _pickAndNext(() => _draft.gender = 'Other'),
              ),
            ],
          ),
        );
      case _Step.age:
        return _NumberPage(
          title: 'How old are you?',
          unit: 'years',
          controller: _age,
          maxLength: 3,
          isValid: (v) => v >= 10 && v <= 100,
          errorText: 'Masukkan umur 10–100 tahun.',
          onContinue: _next,
          active: _steps[_index] == _Step.age,
        );
      case _Step.height:
        return _NumberPage(
          title: 'How tall are you?',
          unit: 'cm',
          controller: _height,
          maxLength: 3,
          isValid: (v) => v >= 100 && v <= 250,
          errorText: 'Masukkan tinggi 100–250 cm.',
          onContinue: _next,
          active: _steps[_index] == _Step.height,
        );
      case _Step.weight:
        return _NumberPage(
          title: 'What’s your weight?',
          unit: 'kg',
          controller: _weight,
          maxLength: 3,
          isValid: (v) => v >= 25 && v <= 300,
          errorText: 'Masukkan berat 25–300 kg.',
          onContinue: _next,
          active: _steps[_index] == _Step.weight,
        );
      case _Step.goal:
        return _QuestionPage(
          title: 'What’s your goal?',
          child: Column(
            children: [
              const SizedBox(height: 70),
              _ImageChoice(
                label: 'Gain muscle',
                image: Assets.goalGain,
                selected: _draft.goal == 'Gain muscle',
                imageWidth: 178,
                onTap: () => _pickAndNext(() {
                  if (_draft.goal != 'Gain muscle') _draft.focusAreas.clear();
                  _draft.goal = 'Gain muscle';
                }),
              ),
              const SizedBox(height: 16),
              _ImageChoice(
                label: 'Lose weight',
                image: Assets.goalLose,
                selected: _draft.goal == 'Lose weight',
                imageWidth: 178,
                onTap: () => _pickAndNext(() {
                  if (_draft.goal != 'Lose weight') _draft.focusAreas.clear();
                  _draft.goal = 'Lose weight';
                }),
              ),
            ],
          ),
        );
      case _Step.focus:
        final focusOptions = _draft.goal == 'Lose weight'
            ? const [
                'Reduce body fat',
                'Improve endurance',
                'Build full-body strength',
                'Improve daily activity',
              ]
            : const [
                'Visible Abs',
                'Defined Chest',
                'Big Arms',
                'Broad Shoulders',
                'Wide Back',
                'Strong Legs',
              ];
        return _MultiChoicePage(
          title: _draft.goal == 'Lose weight'
              ? 'What do you want to focus on for weight loss?'
              : 'What do you want to focus on?',
          options: focusOptions,
          selected: _draft.focusAreas,
          onChanged: () => setState(() {}),
          onContinue: _next,
        );
      case _Step.activity:
        return _ActivityPage(
          value: _activity,
          onChanged: (v) => setState(() => _activity = v),
          onContinue: _next,
        );
      case _Step.smarterChoices:
        return _InfoPage(
          titleSpans: const [
            TextSpan(text: 'Make smarter choices\nwith '),
            TextSpan(text: 'professional\nguidance', style: TextStyle(color: AppColors.button)),
          ],
          body: 'Get instant feedback on your food, healthy recipes tailored to your goal, '
              'and daily tips to help you make the best decisions.',
          illustration: const _NutritionScanCard(),
          onContinue: _next,
        );
      case _Step.motivation:
        return _MultiChoicePage(
          title: 'What motivates you the most?',
          options: const [
            'Support community',
            'Boosting energy',
            'Feeling happier',
            'Being active',
            'Improving sleep',
            'Boosting immunity',
          ],
          selected: _draft.motivations,
          onChanged: () => setState(() {}),
          onContinue: _next,
        );
      case _Step.healthier:
        return _InfoPage(
          titleSpans: const [
            TextSpan(text: 'Wellmate will help you lead\na healthier and happier\nlife'),
          ],
          body: 'Let’s focus on the small steps, and you’ll be there in no time! We want to help you.',
          illustration: const _TeamRing(),
          onContinue: _next,
        );
      case _Step.place:
        return _MultiChoicePage(
          title: 'Where will you work out?',
          options: const ['At home', 'At the gym', 'Studio classes', 'Outdoor', 'Mosque'],
          selected: _draft.places,
          onChanged: () => setState(() {}),
          onContinue: _next,
        );
      case _Step.commitment:
        return _QuestionPage(
          title: 'For how long are you\nready to commit?',
          child: Column(
            children: [
              const SizedBox(height: 34),
              for (final option in const ['At least a year', 'At least 3 months', 'At least a month'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _OptionTile(
                    label: option,
                    selected: _commitment == option,
                    onTap: () => _pickAndNext(() => _commitment = option),
                  ),
                ),
            ],
          ),
        );
      case _Step.name:
        return _NamePage(
          controller: _name,
          onContinue: _next,
          active: _steps[_index] == _Step.name,
        );
      case _Step.trainingDays:
        return _TrainingDaysPage(
          selected: _draft.trainingDays,
          onChanged: () => setState(() {}),
          onContinue: _next,
        );
      case _Step.loading:
        return const Center(
          child: SizedBox(
            width: 64,
            height: 64,
            child: CircularProgressIndicator(strokeWidth: 5, color: AppColors.button),
          ),
        );
    }
  }

  void _pickAndNext(VoidCallback pick) {
    if (_isTransitioning || (_advanceTimer?.isActive ?? false)) return;

    setState(pick);
    _isTransitioning = true;
    _advanceTimer?.cancel();
    _advanceTimer = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      _advanceTimer = null;
      _isTransitioning = false;
      _next();
    });
  }
}

// ---------------------------------------------------------------------------
// Komponen layar onboarding
// ---------------------------------------------------------------------------

class _QuestionPage extends StatelessWidget {
  const _QuestionPage({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.questionTitle),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(subtitle!, style: AppText.m(11, color: AppColors.button)),
          ],
          child,
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 60,
    this.fontSize = 15,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.button : const Color(0xFF2A2A2A),
              width: selected ? 1.2 : 1,
            ),
          ),
          child: Text(label, style: AppText.m(fontSize, weight: FontWeight.w600)),
        ),
      ),
    );
  }
}

class _ImageChoice extends StatelessWidget {
  const _ImageChoice({
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
    this.imageWidth = 130,
  });

  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;
  final double imageWidth;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 150,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? AppColors.button : const Color(0xFF2A2A2A)),
          ),
          child: Stack(
            children: [
              Positioned(
                right: 8,
                bottom: 0,
                width: imageWidth,
                child: Image.asset(image, fit: BoxFit.contain, alignment: Alignment.bottomRight),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 26),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(label, style: AppText.m(17, weight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberPage extends StatefulWidget {
  const _NumberPage({
    required this.title,
    required this.unit,
    required this.controller,
    required this.isValid,
    required this.errorText,
    required this.onContinue,
    required this.active,
    this.maxLength = 3,
  });

  final String title;
  final String unit;
  final TextEditingController controller;
  final bool Function(int value) isValid;
  final String errorText;
  final VoidCallback onContinue;
  final bool active;
  final int maxLength;

  @override
  State<_NumberPage> createState() => _NumberPageState();
}

class _NumberPageState extends State<_NumberPage> {
  final FocusNode _focus = FocusNode();
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    if (widget.active) _requestFocusSoon();
  }

  @override
  void didUpdateWidget(covariant _NumberPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _requestFocusSoon();
  }

  void _requestFocusSoon() {
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (mounted && widget.active) _focus.requestFocus();
    });
  }

  void _changed() {
    if (mounted) setState(() => _touched = true);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  int get _value => int.tryParse(widget.controller.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final valid = widget.isValid(_value);
    final showError = _touched && widget.controller.text.isNotEmpty && !valid;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focus.requestFocus(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: AppText.questionTitle),
            const SizedBox(height: 60),
            Center(
              child: SizedBox(
                width: 240,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: widget.maxLength,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppText.m(64, weight: FontWeight.w700, height: 1.1),
                  cursorColor: AppColors.button,
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: AppText.m(64, weight: FontWeight.w700, color: Colors.white, height: 1.1),
                    counterText: '',
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    isCollapsed: true,
                  ),
                  onSubmitted: (_) {
                    if (valid) widget.onContinue();
                  },
                ),
              ),
            ),
            Center(child: Text(widget.unit, style: AppText.m(17, weight: FontWeight.w500))),
            const SizedBox(height: 10),
            Center(
              child: AnimatedOpacity(
                opacity: showError ? 1 : 0,
                duration: const Duration(milliseconds: 150),
                child: Text(widget.errorText, style: AppText.i(12, color: AppColors.danger)),
              ),
            ),
            const SizedBox(height: 40),
            PrimaryButton(
              label: 'Continue',
              onPressed: valid ? widget.onContinue : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _MultiChoicePage extends StatelessWidget {
  const _MultiChoicePage({
    required this.title,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.onContinue,
  });

  final String title;
  final List<String> options;
  final List<String> selected;
  final VoidCallback onChanged;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.questionTitle),
          const SizedBox(height: 22),
          Center(
            child: Text('Choose all that apply', style: AppText.m(12, color: AppColors.textMuted)),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: options.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final o = options[i];
                final isOn = selected.contains(o);
                return _OptionTile(
                  label: o,
                  height: 58,
                  fontSize: 13,
                  selected: isOn,
                  onTap: () {
                    if (isOn) {
                      selected.remove(o);
                    } else {
                      selected.add(o);
                    }
                    onChanged();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: PrimaryButton(
              label: 'Continue',
              onPressed: selected.isEmpty ? null : onContinue,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityPage extends StatelessWidget {
  const _ActivityPage({required this.value, required this.onChanged, required this.onContinue});

  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onContinue;

  static const List<String> _options = [
    'Not active',
    'Lightly active',
    'Moderately active',
    'Highly active',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('How active are you?', style: AppText.questionTitle),
          const SizedBox(height: 6),
          Text(
            'Think about how you usually spend your day\nand what you do in your free time',
            style: AppText.m(11, color: AppColors.button),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  right: -10,
                  top: 10,
                  bottom: 0,
                  child: Image.asset(Assets.activityMan, fit: BoxFit.contain),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 200,
                    child: SingleChildScrollView(
                      child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final o in _options) ...[
                          _OptionTile(
                            label: o,
                            height: 58,
                            fontSize: 13,
                            selected: value == o,
                            onTap: () => onChanged(o),
                          ),
                          if (value == o) const _Tooltip(),
                          const SizedBox(height: 14),
                        ],
                      ],
                    ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          PrimaryButton(label: 'Continue', onPressed: value.isEmpty ? null : onContinue),
        ],
      ),
    );
  }
}

class _Tooltip extends StatelessWidget {
  const _Tooltip();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        'Your activity level lets us design workouts that challenge you while keeping things enjoyable.',
        style: AppText.m(10, color: AppColors.textSecondary, height: 1.35),
      ),
    );
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({
    required this.titleSpans,
    required this.body,
    required this.illustration,
    required this.onContinue,
  });

  final List<InlineSpan> titleSpans;
  final String body;
  final Widget illustration;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(TextSpan(children: titleSpans), style: AppText.questionTitle),
          Expanded(child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: illustration))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(body, style: AppText.m(11, color: AppColors.textSecondary, height: 1.4)),
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Continue', onPressed: onContinue),
        ],
      ),
    );
  }
}

/// Ilustrasi "Make smarter choices" (ONB-21): kartu kuning dengan foto
/// makanan, garis pindai, dan ringkasan nutrisi.
class _NutritionScanCard extends StatelessWidget {
  const _NutritionScanCard();

  @override
  Widget build(BuildContext context) {
    Widget corner(Alignment a) => Align(
          alignment: a,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              border: Border(
                top: a.y < 0 ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none,
                bottom: a.y > 0 ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none,
                left: a.x < 0 ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none,
                right: a.x > 0 ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none,
              ),
            ),
          ),
        );
    return SizedBox(
      width: 310,
      height: 360,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 30,
            right: 0,
            top: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF36B),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Stack(
                children: [
                  corner(Alignment.topLeft),
                  corner(Alignment.topRight),
                  corner(Alignment.bottomLeft),
                  corner(Alignment.bottomRight),
                  Center(
                    child: ClipOval(
                      child: SizedBox(
                        width: 210,
                        height: 210,
                        child: Image.asset(Assets.foodTunaBowl, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  Center(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 60,
            bottom: 70,
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white),
              ),
              child: Row(
                children: [
                  _nutrient(Icons.water_drop_rounded, '26 g'),
                  _nutrient(Icons.eco_rounded, '67 g'),
                  _nutrient(Icons.local_fire_department_rounded, '628 cal'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nutrient(IconData icon, String value) => Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.button, size: 20),
            const SizedBox(height: 4),
            Text(value, style: AppText.m(11, weight: FontWeight.w600, color: Colors.black)),
          ],
        ),
      );
}

/// Ilustrasi "Wellmate will help you" (ONB-24): tiga atlet dalam cincin kuning.
class _TeamRing extends StatelessWidget {
  const _TeamRing();

  @override
  Widget build(BuildContext context) {
    Widget badge(IconData icon) => Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.button, size: 20),
        );
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 266,
            height: 266,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFEA3D), width: 10),
            ),
          ),
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.button, width: 8),
            ),
          ),
          ClipOval(
            child: SizedBox(
              width: 246,
              height: 246,
              child: Image.asset(Assets.healthierTeam, fit: BoxFit.cover),
            ),
          ),
          Positioned(left: 30, top: 22, child: badge(Icons.thumb_up_alt_rounded)),
          Positioned(right: 24, top: 46, child: badge(Icons.fitness_center_rounded)),
          Positioned(left: 22, bottom: 52, child: badge(Icons.battery_charging_full_rounded)),
        ],
      ),
    );
  }
}

class _NamePage extends StatefulWidget {
  const _NamePage({required this.controller, required this.onContinue, required this.active});

  final TextEditingController controller;
  final VoidCallback onContinue;
  final bool active;

  @override
  State<_NamePage> createState() => _NamePageState();
}

class _NamePageState extends State<_NamePage> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(covariant _NamePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      Future<void>.delayed(const Duration(milliseconds: 350), () {
        if (mounted && widget.active) _focus.requestFocus();
      });
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valid = widget.controller.text.trim().length >= 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What should we call you', style: AppText.m(17, weight: FontWeight.w700)),
          const SizedBox(height: 60),
          TextField(
            controller: widget.controller,
            focusNode: _focus,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.words,
            maxLength: 20,
            style: AppText.m(48, weight: FontWeight.w700),
            decoration: InputDecoration(
              hintText: '...',
              hintStyle: AppText.m(48, weight: FontWeight.w700, color: AppColors.textMuted),
              counterText: '',
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
            onSubmitted: (_) {
              if (valid) widget.onContinue();
            },
          ),
          const SizedBox(height: 50),
          PrimaryButton(label: 'Continue', onPressed: valid ? widget.onContinue : null),
        ],
      ),
    );
  }
}

class _TrainingDaysPage extends StatelessWidget {
  const _TrainingDaysPage({
    required this.selected,
    required this.onChanged,
    required this.onContinue,
  });

  final List<int> selected;
  final VoidCallback onChanged;
  final VoidCallback onContinue;

  static const List<String> _labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  @override
  Widget build(BuildContext context) {
    Widget day(int i) {
      final on = selected.contains(i);
      return Semantics(
        selected: on,
        button: true,
        child: GestureDetector(
          onTap: () {
            if (on) {
              selected.remove(i);
            } else {
              selected.add(i);
            }
            selected.sort();
            onChanged();
          },
          child: SizedBox(
            width: 70,
            height: 70,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 70,
                  height: 70,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: on ? AppColors.button : const Color(0xFFDADADA),
                      width: on ? 3 : 1,
                    ),
                  ),
                  child: Text(
                    _labels[i],
                    style: AppText.m(14, weight: FontWeight.w700, color: Colors.black),
                  ),
                ),
                if (on)
                  Positioned(
                    right: -8,
                    top: -8,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(color: AppColors.button, shape: BoxShape.circle),
                      child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final perWeek = selected.isEmpty ? 4 : selected.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pick training days!', style: AppText.questionTitle),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Text(
              'Great! Based on your data, we recommend $perWeek workouts per week.',
              style: AppText.m(11, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 14,
              children: [for (var i = 0; i < 7; i++) day(i)],
            ),
          ),
          const Spacer(),
          PrimaryButton(label: 'Continue', onPressed: selected.isEmpty ? null : onContinue),
        ],
      ),
    );
  }
}
