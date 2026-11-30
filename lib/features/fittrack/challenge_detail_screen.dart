import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/fittrack_models.dart';
import '../../providers/fittrack_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wellmate_widgets.dart';

// Halaman detail dan progres challenge (misalnya 30 Days Push Up)
class ChallengeDetailScreen extends StatelessWidget {
  final ChallengeProgram challenge;

  const ChallengeDetailScreen({super.key, required this.challenge});

  @override
  Widget build(BuildContext context) {
    // Mendengarkan perubahan progres challenge dari FitTrackProvider
    return Consumer<FitTrackProvider>(
      builder: (context, provider, _) {
        final isJoined = provider.isChallengeJoined(challenge.id);
        final isCheckedToday = provider.isCheckedInToday(challenge.id);
        final checkInDays = provider.getCheckInDays(challenge.id);
        final totalReps = provider.getTotalReps(challenge.id);
        final totalCalories = provider.getTotalCalories(challenge.id);
        final ratio = provider.getProgressRatio(challenge.id, challenge.totalDays);
        final percent = (ratio * 100).round();

        return Scaffold(
          backgroundColor: AppTheme.backgroundBlack,
          body: Stack(
            children: [
              const AmbientGlow(),

              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header challenge dengan gambar dan statistik harian
                    _buildChallengeHeader(context),

                    if (!isJoined) ...[
                      // Jarak kosong sebelum tombol Join Challenge di bawah
                      const SizedBox(height: 180),
                    ] else ...[
                      // Bagian progres & statistik setelah user bergabung
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Kartu Your Progress
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceCard,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Your Progress',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '$percent%',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                      const Text(
                                        '100%',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 10,
                                      backgroundColor: const Color(0xFF2C2C2E),
                                      valueColor: const AlwaysStoppedAnimation(
                                        AppTheme.primaryGold,
                                      ),
                                    ),
                                  ),
                                  if (!isCheckedToday) ...[
                                    const SizedBox(height: 20),
                                    ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                ChallengeCheckInScreen(
                                              challenge: challenge,
                                              dayNumber: checkInDays + 1,
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Check in hari ini'),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            const Text(
                              'Statistik',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Kartu Statistik (Total Repetisi, Check-in, Kalori)
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceCard,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                children: [
                                  _buildStatRow('Total Repetisi', '$totalReps'),
                                  const SizedBox(height: 14),
                                  _buildStatRow(
                                    'Check-in',
                                    checkInDays == 0 ? '0' : '$checkInDays hari',
                                  ),
                                  const SizedBox(height: 14),
                                  _buildStatRow(
                                    'Kalori terbakar',
                                    '$totalCalories',
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Tombol utama di bagian bawah (Join Challenge atau Good Job!)
              if (!isJoined)
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 32,
                  child: ElevatedButton(
                    onPressed: () async {
                      await provider.joinChallenge(challenge.id);
                      if (!context.mounted) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChallengeJoinedScreen(),
                        ),
                      );
                    },
                    child: const Text('Join Challenge'),
                  ),
                )
              else if (isCheckedToday)
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 32,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Good Job!'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChallengeHeader(BuildContext context) {
    return SizedBox(
      height: 320,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            challenge.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                Container(color: AppTheme.surfaceCard),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.35),
                  Colors.black.withValues(alpha: 0.85),
                  AppTheme.backgroundBlack,
                ],
              ),
            ),
          ),
          const Positioned(
            top: 48,
            left: 20,
            child: BackCircleButton(),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 24,
            child: Column(
              children: [
                Text(
                  challenge.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  challenge.description,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.local_fire_department_outlined,
                      color: AppTheme.calorieOrange,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${challenge.caloriesPerDay} calories/days',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    const SizedBox(width: 24),
                    const Icon(
                      Icons.access_time,
                      color: AppTheme.durationBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${challenge.totalDays} Days',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 15),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// Halaman sukses setelah klik Join Challenge ("Yey!")
class ChallengeJoinedScreen extends StatelessWidget {
  const ChallengeJoinedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      body: Stack(
        children: [
          const Positioned(
            top: 48,
            left: 20,
            child: BackCircleButton(),
          ),
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.successGreen,
                  size: 130,
                ),
                SizedBox(height: 20),
                Text(
                  'Yey!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 32,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mulai'),
            ),
          ),
        ],
      ),
    );
  }
}

// Halaman target harian sebelum memulai input repetisi (Day - X)
class ChallengeCheckInScreen extends StatelessWidget {
  final ChallengeProgram challenge;
  final int dayNumber;

  const ChallengeCheckInScreen({
    super.key,
    required this.challenge,
    required this.dayNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      body: Stack(
        children: [
          const AmbientGlow(),

          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 240,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        challenge.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            Container(color: AppTheme.surfaceCard),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              AppTheme.backgroundBlack,
                            ],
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
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Text(
                        'Day - $dayNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Target hari ini',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${challenge.targetRepsPerDay} Repitisi',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChallengeRepInputScreen(
                                challenge: challenge,
                                dayNumber: dayNumber,
                              ),
                            ),
                          );
                        },
                        child: const Text('Mulai Latihan'),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'atau',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChallengeRepInputScreen(
                                challenge: challenge,
                                dayNumber: dayNumber,
                              ),
                            ),
                          );
                        },
                        child: const Text('Input Manual'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Halaman untuk memasukkan jumlah repetisi latihan dan menyimpannya
class ChallengeRepInputScreen extends StatefulWidget {
  final ChallengeProgram challenge;
  final int dayNumber;

  const ChallengeRepInputScreen({
    super.key,
    required this.challenge,
    required this.dayNumber,
  });

  @override
  State<ChallengeRepInputScreen> createState() =>
      _ChallengeRepInputScreenState();
}

class _ChallengeRepInputScreenState extends State<ChallengeRepInputScreen> {
  final TextEditingController _repController = TextEditingController(text: '18');

  @override
  void dispose() {
    _repController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Day - ${widget.dayNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Kotak input jumlah repetisi
                  Container(
                    width: 240,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCard,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _repController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                          ),
                        ),
                        const Text(
                          'Repetisi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Tombol SIMPAN
          Positioned(
            left: 20,
            right: 20,
            bottom: 32,
            child: ElevatedButton(
              onPressed: () async {
                final reps = int.tryParse(_repController.text) ?? 18;
                final calories = (reps * 2.5).round();

                await context.read<FitTrackProvider>().completeChallengeCheckIn(
                      challengeId: widget.challenge.id,
                      reps: reps,
                      calories: calories,
                    );

                if (!context.mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChallengeCheckInSuccessScreen(),
                  ),
                );
              },
              child: const Text('SIMPAN'),
            ),
          ),
        ],
      ),
    );
  }
}

// Halaman sukses check-in harian ("Check-in Succed")
class ChallengeCheckInSuccessScreen extends StatelessWidget {
  const ChallengeCheckInSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundBlack,
      body: Stack(
        children: [
          const Positioned(
            top: 48,
            left: 20,
            child: BackCircleButton(),
          ),
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.successGreen,
                  size: 130,
                ),
                SizedBox(height: 20),
                Text(
                  'Check-in Succed',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 32,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('see progress'),
            ),
          ),
        ],
      ),
    );
  }
}
