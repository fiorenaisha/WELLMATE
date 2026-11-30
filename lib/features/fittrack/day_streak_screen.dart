import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/fittrack_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wellmate_widgets.dart';

// Halaman Day Streak untuk melihat jumlah hari aktif latihan berturut-turut
class DayStreakScreen extends StatelessWidget {
  const DayStreakScreen({super.key});

  static const List<String> _dayLabels = [
    'WE',
    'TH',
    'FR',
    'SA',
    'SU',
    'MO',
    'TU',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<FitTrackProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundBlack,
          body: Stack(
            children: [
              const AmbientGlow(),

              const Positioned(
                top: 48,
                left: 20,
                child: BackCircleButton(),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),

                      // Ikon api dengan lencana angka streak
                      Stack(
                        alignment: Alignment.bottomLeft,
                        children: [
                          const Icon(
                            Icons.local_fire_department,
                            color: AppTheme.calorieOrange,
                            size: 130,
                          ),
                          Positioned(
                            left: 8,
                            bottom: 8,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppTheme.calorieOrange,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 3,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${provider.streakCount}',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Day Streak!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'The goal is at least 2 workouts a week.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),

                      const SizedBox(height: 28),

                      // Deretan lingkaran hari dalam seminggu
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_dayLabels.length, (index) {
                          final isActive = provider.weeklyActiveDays[index];
                          return Container(
                            width: 34,
                            height: 34,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isActive
                                  ? AppTheme.primaryGold
                                  : Colors.transparent,
                              border: Border.all(
                                color: AppTheme.primaryGold,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                _dayLabels[index],
                                style: TextStyle(
                                  color: isActive ? Colors.black : Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 28),

                      // Tombol Share putih
                      SizedBox(
                        width: 170,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Streak dibagikan!'),
                              ),
                            );
                          },
                          child: const Text('Share'),
                        ),
                      ),

                      const Spacer(flex: 3),

                      // Kartu pengingat di bagian bawah
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6CF86),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: AppTheme.primaryGold,
                              child: const Icon(
                                Icons.calendar_today_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Keep your streak alive',
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Finish at least one more workout in the next 7 days.',
                                    style: TextStyle(
                                      color: Colors.black87,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
