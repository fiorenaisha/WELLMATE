import 'package:flutter/material.dart';

import '../../../core/widgets/wm_widgets.dart';
import '../data/recipes.dart';
import 'nutrifit_widgets.dart';

/// Daftar resep per kategori (NUT-04, NUT-06, NUT-07) dan
/// empty state bila tidak ada resep di rentang harga (NUT-05).
class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key, this.category, this.budget});

  final String? category;
  final BudgetRange? budget;

  @override
  Widget build(BuildContext context) {
    final recipes = category == null
        ? Recipes.all.where((r) => budget!.contains(r.priceK)).toList()
        : Recipes.inCategory(category!, budget: budget);
    final title = category ?? 'Budget ${budget!.label}';
    final what = (category ?? 'makanan').toLowerCase();
    return WmScaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: title),
            Expanded(
              child: recipes.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(36, 40, 36, 0),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: MessageBox(
                          message: budget == null
                              ? 'Maaf, menu $what belum tersedia.'
                              : 'Maaf, menu $what dengan harga ${budget!.label} belum tersedia.',
                          secondary: budget == null ? null : 'Coba sesuaikan rentang harga anda',
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(30, 24, 30, 30),
                      children: [for (final r in recipes) RecipeRow(recipe: r)],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
