import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/recipes.dart';
import 'category_screen.dart';
import 'nutrifit_widgets.dart';

/// NUT-02 / NUT-03 Filter: Budget + jenis makanan → Find.
class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  BudgetRange? _budget;
  String? _category;
  bool _dropdownOpen = false;

  void _find() {
    if (_budget == null && _category == null) {
      showWmSnack(context, 'Pilih budget atau jenis makanan terlebih dahulu.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryScreen(category: _category, budget: _budget),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WmScaffold(
      streak: false,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 30),
          children: [
            const ScreenHeader(title: 'Filter'),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 30, 30, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Budget', style: AppText.m(20, weight: FontWeight.w700, color: AppColors.textMuted)),
                  const SizedBox(height: 10),
                  _BudgetDropdown(
                    value: _budget,
                    open: _dropdownOpen,
                    onToggle: () => setState(() => _dropdownOpen = !_dropdownOpen),
                    onSelected: (b) => setState(() {
                      _budget = b;
                      _dropdownOpen = false;
                    }),
                  ),
                  const SizedBox(height: 28),
                  Text('Meals', style: AppText.m(13, weight: FontWeight.w600, color: AppColors.textMuted)),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 85 / 45,
                    children: [
                      for (final c in Recipes.categories)
                        CategoryChip(
                          label: c,
                          selected: _category == c,
                          onTap: () => setState(() => _category = _category == c ? null : c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  PrimaryButton(label: 'Find', height: 41, onPressed: _find),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetDropdown extends StatelessWidget {
  const _BudgetDropdown({
    required this.value,
    required this.open,
    required this.onToggle,
    required this.onSelected,
  });

  final BudgetRange? value;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<BudgetRange?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: SizedBox(
              height: 41,
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      value?.label ?? 'Budget',
                      style: AppText.m(12, color: value == null ? AppColors.textMuted : Colors.white),
                    ),
                  ),
                  Icon(
                    open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 10),
                ],
              ),
            ),
          ),
          if (open) ...[
            for (final b in BudgetRange.all)
              InkWell(
                onTap: () => onSelected(b),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.centerLeft,
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFF2C2C2E))),
                  ),
                  child: Text(
                    b.label,
                    style: AppText.m(11, color: value == b ? AppColors.button : Colors.white),
                  ),
                ),
              ),
            if (value != null)
              InkWell(
                onTap: () => onSelected(null),
                child: Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.centerLeft,
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFF2C2C2E))),
                  ),
                  child: Text('Hapus budget', style: AppText.m(11, color: AppColors.textMuted)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
