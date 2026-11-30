import 'package:flutter/material.dart';
import '../../models/nutrifit_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wellmate_widgets.dart';

// Halaman detail menu makanan beserta tabel daftar bahan (Ingredients)
class FoodDetailScreen extends StatelessWidget {
  final FoodMenu menu;

  const FoodDetailScreen({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Foto makanan besar di bagian atas dengan tombol kembali
            Stack(
              children: [
                SizedBox(
                  height: 310,
                  width: double.infinity,
                  child: Image.network(
                    menu.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: AppTheme.surfaceCard,
                      child: const Icon(
                        Icons.restaurant,
                        color: AppTheme.primaryGold,
                        size: 54,
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  top: 48,
                  left: 20,
                  child: BackCircleButton(),
                ),
              ],
            ),

            // Konten informasi makanan dan bahan yang sedikit menimpa foto
            Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppTheme.backgroundBlack,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul makanan rata tengah
                    Center(
                      child: Text(
                        menu.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Informasi kalori dan waktu persiapan
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            const Icon(
                              Icons.local_fire_department_outlined,
                              color: AppTheme.calorieOrange,
                              size: 24,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${menu.calories} kcal',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 48),
                        Column(
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: AppTheme.durationBlue,
                              size: 24,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${menu.prepMinutes} min',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Ingredients',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Tabel daftar bahan makanan
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: List.generate(
                          menu.ingredients.length,
                          (index) {
                            final item = menu.ingredients[index];
                            return Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 16,
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 90,
                                        child: Text(
                                          item.amount,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          item.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (index < menu.ingredients.length - 1)
                                  const Divider(
                                    height: 1,
                                    color: Colors.white12,
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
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
