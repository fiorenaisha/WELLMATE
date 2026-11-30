import 'package:flutter/material.dart';
import '../../models/nutrifit_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wellmate_widgets.dart';
import 'food_detail_screen.dart';

// Halaman daftar menu makanan per kategori (contoh: Breakfast, Salad)
class NutriCategoryScreen extends StatefulWidget {
  final String categoryTitle;
  final int? initialMaxPriceK;

  const NutriCategoryScreen({
    super.key,
    required this.categoryTitle,
    this.initialMaxPriceK,
  });

  @override
  State<NutriCategoryScreen> createState() => _NutriCategoryScreenState();
}

class _NutriCategoryScreenState extends State<NutriCategoryScreen> {
  // Filter harga saat ini ('all', '15k', '21-30k')
  late String _priceFilter;

  @override
  void initState() {
    super.initState();
    if (widget.initialMaxPriceK == 15) {
      _priceFilter = '15k';
    } else if (widget.initialMaxPriceK == 30) {
      _priceFilter = '21-30k';
    } else {
      _priceFilter = 'all';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Menyaring daftar menu sesuai kategori dan filter harga
    final List<FoodMenu> filteredMenus = NutriFitData.menus.where((menu) {
      final matchesCategory = menu.category == widget.categoryTitle;
      if (!matchesCategory) return false;

      if (_priceFilter == '15k') {
        // Simulasi kondisi kosong khusus Breakfast 15K sesuai desain UI
        if (widget.categoryTitle == 'Breakfast') return false;
        return menu.priceK <= 15;
      } else if (_priceFilter == '21-30k') {
        return menu.priceK >= 21 && menu.priceK <= 30;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      body: Stack(
        children: [
          const AmbientGlow(),

          SafeArea(
            child: Column(
              children: [
                // Header atas berisi tombol kembali, judul kategori, dan tombol filter
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BackCircleButton(),
                      Text(
                        widget.categoryTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.tune, color: Colors.white),
                        color: AppTheme.surfaceCard,
                        onSelected: (val) => setState(() => _priceFilter = val),
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'all',
                            child: Text('Semua Harga'),
                          ),
                          PopupMenuItem(
                            value: '15k',
                            child: Text('Harga 15K'),
                          ),
                          PopupMenuItem(
                            value: '21-30k',
                            child: Text('Harga 21K - 30K'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Daftar menu atau kotak pesan kosong jika filter tidak cocok
                Expanded(
                  child: filteredMenus.isEmpty
                      ? _buildEmptyFilterMessage()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          itemCount: filteredMenus.length,
                          itemBuilder: (context, index) {
                            return _buildFoodRow(filteredMenus[index]);
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Pesan jika rentang harga tidak tersedia (sesuai breakfast-1.png)
  Widget _buildEmptyFilterMessage() {
    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Maaf, menu ${widget.categoryTitle.toLowerCase()} dengan harga ${_priceFilter.toUpperCase()} belum tersedia.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Coba sesuaikan rentang harga anda',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Baris item makanan dengan foto di kiri dan lencana harga kuning di kanan bawah
  Widget _buildFoodRow(FoodMenu menu) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FoodDetailScreen(menu: menu)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                menu.imageUrl,
                width: 96,
                height: 96,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 96,
                  height: 96,
                  color: AppTheme.surfaceCard,
                  child: const Icon(
                    Icons.restaurant,
                    color: AppTheme.primaryGold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 96,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      menu.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${menu.calories} kcal  •  ${menu.prepMinutes}m',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGold,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${menu.priceK} K',
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
