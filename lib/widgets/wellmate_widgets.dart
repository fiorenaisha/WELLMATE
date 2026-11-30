import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Efek cahaya emas lembut di pojok kanan atas layar
class AmbientGlow extends StatelessWidget {
  const AmbientGlow({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: -60,
      right: -30,
      child: IgnorePointer(
        child: Container(
          width: 240,
          height: 300,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppTheme.primaryGold.withValues(alpha: 0.28),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Tombol kembali berbentuk lingkaran gelap sesuai desain UI/UX
class BackCircleButton extends StatelessWidget {
  const BackCircleButton({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: Colors.black.withValues(alpha: 0.55),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white,
          size: 18,
        ),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}

// Bar navigasi bawah bersama untuk FitTrack dan NutriFit
class WellMateBottomNav extends StatelessWidget {
  final int activeTab; // 0: Home, 1: Tracker, 2: FitTrack, 3: NutriFit, 4: Profile
  final VoidCallback onHomeTap;
  final VoidCallback onTrackerTap;
  final VoidCallback onFitTrackTap;
  final VoidCallback onNutriFitTap;
  final VoidCallback onProfileTap;

  const WellMateBottomNav({
    super.key,
    required this.activeTab,
    required this.onHomeTap,
    required this.onTrackerTap,
    required this.onFitTrackTap,
    required this.onNutriFitTap,
    required this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      decoration: const BoxDecoration(
        color: Color(0xFF141416),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavIcon(
            icon: Icons.home_outlined,
            isActive: activeTab == 0,
            onTap: onHomeTap,
          ),
          _buildNavIcon(
            icon: Icons.smart_toy_outlined,
            isActive: activeTab == 1,
            onTap: onTrackerTap,
          ),
          _buildNavIcon(
            icon: Icons.track_changes,
            isActive: activeTab == 2,
            onTap: onFitTrackTap,
          ),
          _buildNavIcon(
            icon: Icons.apple,
            isActive: activeTab == 3,
            onTap: onNutriFitTap,
          ),
          _buildNavIcon(
            icon: Icons.person_outline,
            isActive: activeTab == 4,
            onTap: onProfileTap,
          ),
        ],
      ),
    );
  }

  // Membuat ikon navigasi, tombol aktif tampil sebagai lingkaran kuning menonjol
  Widget _buildNavIcon({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    if (isActive) {
      return GestureDetector(
        onTap: onTap,
        child: Transform.translate(
          offset: const Offset(0, -14),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppTheme.primaryGold,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryGold.withValues(alpha: 0.35),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
        ),
      );
    }

    return IconButton(
      icon: Icon(icon, color: Colors.white54, size: 26),
      onPressed: onTap,
    );
  }
}
