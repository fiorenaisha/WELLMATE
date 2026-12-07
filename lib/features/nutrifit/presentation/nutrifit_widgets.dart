import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/recipes.dart';
import 'recipe_detail_screen.dart';

/// Ikon kategori (Top Categories & Filter).
IconData categoryIcon(String category) {
  switch (category) {
    case 'Breakfast':
      return Icons.free_breakfast_outlined;
    case 'Launch':
      return Icons.lunch_dining_outlined;
    case 'Dinner':
      return Icons.dinner_dining_outlined;
    case 'Sugar Free':
      return Icons.no_food_outlined;
    case 'Low Calories':
      return Icons.local_fire_department_outlined;
    case 'Vegetarian':
      return Icons.eco_outlined;
    case 'Snack':
      return Icons.cookie_outlined;
    case 'Salad':
      return Icons.rice_bowl_outlined;
    case 'Soup':
      return Icons.soup_kitchen_outlined;
    default:
      return Icons.restaurant_outlined;
  }
}

/// Chip kategori 85×45 (normal: gelap, terpilih: putih — board "other").
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.black : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? Colors.white : const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: SizedBox(
            width: 85,
            height: 45,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(categoryIcon(label), size: 15, color: fg),
                const SizedBox(height: 3),
                Text(label, style: AppText.m(8, weight: FontWeight.w500, color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lencana harga kuning "25 K".
class PriceBadge extends StatelessWidget {
  const PriceBadge({super.key, required this.priceK});

  final int priceK;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text('$priceK K', style: AppText.m(9, weight: FontWeight.w700, color: Colors.black)),
    );
  }
}

/// Teks meta "380 kcal • 10m" (font monospace seperti di Figma).
class RecipeMeta extends StatelessWidget {
  const RecipeMeta(this.recipe, {super.key, this.size = 10});

  final Recipe recipe;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      recipe.meta,
      style: TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: const ['Courier', 'RobotoMono', 'Menlo'],
        fontSize: size,
        color: AppColors.textSecondary,
      ),
    );
  }
}

/// Kartu resep horizontal di beranda NutriFit (278 lebar).
class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return TapScale(
      onTap: () => openRecipe(context, recipe),
      child: Container(
        width: 278,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 160,
              width: 278,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(recipe.image, fit: BoxFit.cover),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text('\$', style: AppText.m(10, weight: FontWeight.w800, color: Colors.black)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.m(14, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      RecipeMeta(recipe),
                      const Spacer(),
                      PriceBadge(priceK: recipe.priceK),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris resep di layar kategori (NUT-04 / NUT-06).
class RecipeRow extends StatelessWidget {
  const RecipeRow({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openRecipe(context, recipe),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: SizedBox(
          height: 100,
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(recipe.image, width: 100, height: 100, fit: BoxFit.cover),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.m(15, weight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        RecipeMeta(recipe),
                        const Spacer(),
                        PriceBadge(priceK: recipe.priceK),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void openRecipe(BuildContext context, Recipe recipe) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => RecipeDetailScreen(recipe: recipe)),
  );
}
