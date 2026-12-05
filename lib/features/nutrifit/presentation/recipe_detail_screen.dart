import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/recipes.dart';

/// NUT-08 / NUT-09 "food menu": Ingredients & Preparation.
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 411,
            child: Image.asset(r.image, fit: BoxFit.cover),
          ),
          ListView(
            padding: const EdgeInsets.only(top: 370, bottom: 40),
            children: [
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.fromLTRB(29, 34, 29, 0),
                child: Column(
                  children: [
                    Text(
                      r.name,
                      textAlign: TextAlign.center,
                      style: AppText.m(26, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Stat(
                          icon: Icons.local_fire_department_outlined,
                          color: const Color(0xFFFF7A1A),
                          value: '${r.kcal} kcal',
                        ),
                        const SizedBox(width: 50),
                        _Stat(
                          icon: Icons.schedule_rounded,
                          color: const Color(0xFF3D6BFF),
                          value: '${r.minutes} min',
                        ),
                      ],
                    ),
                    const SizedBox(height: 26),
                    Row(
                      children: [
                        _TabLabel(label: 'Ingredients', active: _tab == 0, onTap: () => setState(() => _tab = 0)),
                        const SizedBox(width: 26),
                        _TabLabel(label: 'Preparation', active: _tab == 1, onTap: () => setState(() => _tab = 1)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _tab == 0
                          ? _Ingredients(key: const ValueKey('ing'), recipe: r)
                          : _Preparation(key: const ValueKey('prep'), recipe: r),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(left: 29, top: top + 12, child: const WmBackButton(light: true)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.value});

  final IconData icon;
  final Color color;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(value, style: AppText.m(14, weight: FontWeight.w700)),
      ],
    );
  }
}

class _TabLabel extends StatelessWidget {
  const _TabLabel({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: active,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppText.m(14, weight: FontWeight.w700, color: active ? Colors.white : AppColors.textMuted),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              width: active ? 40 : 0,
              color: AppColors.button,
            ),
          ],
        ),
      ),
    );
  }
}

class _Ingredients extends StatelessWidget {
  const _Ingredients({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final items = recipe.ingredients;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                border: i == items.length - 1
                    ? null
                    : const Border(bottom: BorderSide(color: Color(0xFF2C2C2E))),
              ),
              child: Row(
                children: [
                  SizedBox(width: 90, child: Text(items[i].amount, style: AppText.i(12))),
                  Expanded(child: Text(items[i].name, style: AppText.i(12))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Preparation extends StatelessWidget {
  const _Preparation({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < recipe.steps.length; i++)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1E),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Step ${i + 1}', style: AppText.m(13, weight: FontWeight.w700, color: AppColors.button)),
                const SizedBox(height: 6),
                Text(recipe.steps[i], style: AppText.i(13, color: AppColors.textSecondary, height: 1.45)),
              ],
            ),
          ),
      ],
    );
  }
}
