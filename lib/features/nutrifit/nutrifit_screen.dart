import 'package:flutter/material.dart';
import '../../models/nutrifit_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wellmate_widgets.dart';
import '../fittrack/day_streak_screen.dart';
import '../fittrack/fittrackscreen.dart';
import 'food_detail_screen.dart';
import 'nutri_category_screen.dart';

// Halaman utama NutriFit (menu makanan sehat dan kategori nutrisi)
class NutriFitScreen extends StatefulWidget {
  const NutriFitScreen({super.key});

  @override
  State<NutriFitScreen> createState() => _NutriFitScreenState();
}

class _NutriFitScreenState extends State<NutriFitScreen> {
  // Daftar 9 kategori utama di grid Top Categories
  final List<Map<String, dynamic>> _topCategories = const [
    {'title': 'Breakfast', 'icon': Icons.free_breakfast_outlined},
    {'title': 'Launch', 'icon': Icons.lunch_dining_outlined},
    {'title': 'Dinner', 'icon': Icons.dinner_dining_outlined},
    {'title': 'Sugar Free', 'icon': Icons.no_drinks_outlined},
    {'title': 'Low Calories', 'icon': Icons.local_fire_department_outlined},
    {'title': 'Vegetarian', 'icon': Icons.eco_outlined},
    {'title': 'Snack', 'icon': Icons.cookie_outlined},
    {'title': 'Salad', 'icon': Icons.rice_bowl_outlined},
    {'title': 'Soup', 'icon': Icons.soup_kitchen_outlined},
  ];

  // Filter harga maksimal yang dipilih dari tombol filter kanan atas
  int? _maxPriceFilter;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final featuredMenus =
        NutriFitData.menus.where((m) => m.category == 'Featured').toList();

    return Scaffold(
      backgroundColor: colors.surface,
      extendBody: true,

      // Navigasi bawah dengan ikon Apel (NutriFit) aktif
      bottomNavigationBar: WellMateBottomNav(
        activeTab: 3,
        onHomeTap: () {},
        onTrackerTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DayStreakScreen()),
          );
        },
        onFitTrackTap: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const FitTrackScreen()),
          );
        },
        onNutriFitTap: () {},
        onProfileTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DayStreakScreen()),
          );
        },
      ),

      body: Stack(
        children: [
          const AmbientGlow(),

          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // Header NutriFit dan tombol Filter
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NutriFit',
                            style: textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Free to Try',
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white12,
                        child: IconButton(
                          icon: const Icon(
                            Icons.filter_alt,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed: _showPriceFilterDialog,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Carousel menu pilihan (Free to Try)
                  SizedBox(
                    height: 315,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: featuredMenus.length,
                      itemBuilder: (context, index) {
                        return _buildFeaturedCard(featuredMenus[index]);
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Grid 3x3 Top Categories
                  Text(
                    'Top Categories',
                    style: textTheme.titleLarge,
                  ),

                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.0,
                    children: _topCategories.map((cat) {
                      return _buildCategoryChip(
                        title: cat['title'] as String,
                        icon: cat['icon'] as IconData,
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Daftar section menu per kategori
                  _buildHorizontalMenuSection('Breakfast'),
                  _buildHorizontalMenuSection('Launch'),
                  _buildHorizontalMenuSection('Dinner'),
                  _buildHorizontalMenuSection('Salad'),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu besar untuk menu Free to Try
  Widget _buildFeaturedCard(FoodMenu menu) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FoodDetailScreen(menu: menu)),
        );
      },
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto makanan dengan lencana kalori, durasi, dan harga
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: Image.network(
                    menu.imageUrl,
                    width: 280,
                    height: 195,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 280,
                      height: 195,
                      color: AppTheme.surfaceHigh,
                      child: const Icon(
                        Icons.restaurant,
                        color: AppTheme.primaryGold,
                        size: 40,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Row(
                    children: [
                      _buildOverlayTag('${menu.calories} kcal'),
                      const SizedBox(width: 6),
                      _buildOverlayTag('${menu.prepMinutes}m'),
                    ],
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Text(
                    '${menu.priceK}k',
                    style: const TextStyle(
                      color: AppTheme.primaryGold,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    menu.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlayTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }

  // Tombol kotak kecil kategori di grid Top Categories
  Widget _buildCategoryChip({
    required String title,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NutriCategoryScreen(
              categoryTitle: title,
              initialMaxPriceK: _maxPriceFilter,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Section daftar menu geser horizontal per kategori (Breakfast, Launch, Dinner, Salad)
  Widget _buildHorizontalMenuSection(String categoryTitle) {
    final items = NutriFitData.menus
        .where((m) => m.category == categoryTitle)
        .toList();

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NutriCategoryScreen(
                  categoryTitle: categoryTitle,
                  initialMaxPriceK: _maxPriceFilter,
                ),
              ),
            );
          },
          child: Text(
            categoryTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 215,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final menu = items[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FoodDetailScreen(menu: menu),
                    ),
                  );
                },
                child: Container(
                  width: 240,
                  margin: const EdgeInsets.only(right: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: Image.network(
                              menu.imageUrl,
                              width: 240,
                              height: 130,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 240,
                                height: 130,
                                color: AppTheme.surfaceHigh,
                              ),
                            ),
                          ),
                          // Lencana ikon dolar kuning di kanan bawah foto
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryGold,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                '\$',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              menu.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${menu.calories} kcal  •  ${menu.prepMinutes}m',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 22),
      ],
    );
  }

  // Modal sederhana untuk memilih filter harga menu NutriFit
  void _showPriceFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Rentang Harga',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: _maxPriceFilter == null,
                    onSelected: (_) {
                      setState(() => _maxPriceFilter = null);
                      Navigator.pop(context);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('15 K'),
                    selected: _maxPriceFilter == 15,
                    onSelected: (_) {
                      setState(() => _maxPriceFilter = 15);
                      Navigator.pop(context);
                    },
                  ),
                  ChoiceChip(
                    label: const Text('21 - 30 K'),
                    selected: _maxPriceFilter == 30,
                    onSelected: (_) {
                      setState(() => _maxPriceFilter = 30);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
