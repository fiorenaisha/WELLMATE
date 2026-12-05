import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/wm_widgets.dart';
import '../data/recipes.dart';
import 'category_screen.dart';
import 'filter_screen.dart';
import 'nutrifit_widgets.dart';

/// NUT-01 beranda NutriFit.
class NutriFitScreen extends StatelessWidget {
  const NutriFitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final featured = Recipes.freeToTry;
    return WmScaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 20, bottom: 130),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('NutriFit', style: AppText.m(25, weight: FontWeight.w700)),
                        Text('Free to Try', style: AppText.m(12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Material(
                    color: const Color(0xFF3A3A3C),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Filter',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => const FilterScreen()),
                      ),
                      icon: const Icon(Icons.filter_alt_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 382,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                scrollDirection: Axis.horizontal,
                itemCount: featured.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) => _FeaturedCard(recipe: featured[i]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 14),
              child: Text('Top Categories', style: AppText.m(15, weight: FontWeight.w700)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 85 / 45,
                children: [
                  for (final c in Recipes.categories)
                    CategoryChip(
                      label: c,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => CategoryScreen(category: c)),
                      ),
                    ),
                ],
              ),
            ),
            for (final section in Recipes.homeSections) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 12),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => CategoryScreen(category: section)),
                  ),
                  child: Text(section, style: AppText.m(15, weight: FontWeight.w700)),
                ),
              ),
              SizedBox(
                height: 236,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  scrollDirection: Axis.horizontal,
                  itemCount: Recipes.inCategory(section).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => RecipeCard(recipe: Recipes.inCategory(section)[i]),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    Widget tag(String t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xCC1C1C1E),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(t, style: AppText.m(9, weight: FontWeight.w600)),
        );
    return GestureDetector(
      onTap: () => openRecipe(context, recipe),
      child: Container(
        width: 308,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 256,
              width: 308,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(recipe.image, fit: BoxFit.cover),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Row(
                      children: [
                        tag('${recipe.kcal} kcal'),
                        const SizedBox(width: 6),
                        tag('${recipe.minutes}m'),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 14,
                    bottom: 12,
                    child: Text(
                      '${recipe.priceK}k',
                      style: AppText.m(16, weight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.m(14, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipe.subtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.m(11, color: AppColors.button, height: 1.4),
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
