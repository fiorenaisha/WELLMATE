import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../fitconnect/presentation/fitconnect_screen.dart';
import '../fittrack/fittrackscreen.dart';
import '../home/home_screen.dart';
import '../nutrifit/presentation/nutrifit_screen.dart';
import '../profile/presentation/profile_screen.dart';

/// Kerangka utama dengan bottom navbar 5 tab (komponen "Navbar" di Figma):
/// Home, FitConnect, FitTrack, NutriFit, Profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  static MainShellState? of(BuildContext context) =>
      context.findAncestorStateOfType<MainShellState>();

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  late int _index = widget.initialIndex;
  final GlobalKey<FitConnectScreenState> _fitConnectKey = GlobalKey<FitConnectScreenState>();

  static const int home = 0;
  static const int fitConnect = 1;
  static const int fitTrack = 2;
  static const int nutriFit = 3;
  static const int profile = 4;

  void goTo(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  void _onBubbleTap() {
    if (_index == fitConnect) {
      _fitConnectKey.currentState?.openCreatePost();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomeScreen(),
      FitConnectScreen(key: _fitConnectKey),
      const FitTrackScreen(),
      const NutriFitScreen(),
      const ProfileScreen(),
    ];
    return PopScope(
      // Tombol Back di Android mengarahkan ke tab Home dulu sebelum keluar
      canPop: _index == home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != home) {
          setState(() => _index = home);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        body: Stack(
          children: [
            for (var i = 0; i < pages.length; i++)
              IgnorePointer(
                ignoring: i != _index,
                child: TickerMode(
                  enabled: i == _index,
                  child: AnimatedOpacity(
                    opacity: i == _index ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: pages[i],
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: WmNavBar(
          index: _index,
          onTap: goTo,
          onBubbleTap: _onBubbleTap,
        ),
      ),
    );
  }
}

class WmNavBar extends StatelessWidget {
  const WmNavBar({
    super.key,
    required this.index,
    required this.onTap,
    required this.onBubbleTap,
  });

  final int index;
  final ValueChanged<int> onTap;
  final VoidCallback onBubbleTap;

  static const double barHeight = 77;
  static const double overhang = 20;

  static const List<_NavItem> _items = [
    _NavItem('Home', Icons.home_outlined, Icons.home_rounded),
    _NavItem('FitConnect', Icons.diversity_3_outlined, Icons.add_rounded),
    _NavItem('FitTrack', Icons.track_changes_rounded, Icons.track_changes_rounded),
    _NavItem('NutriFit', Icons.eco_outlined, Icons.eco_rounded),
    _NavItem('Profile', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    // Tinggi bar 77 seperti Figma; bertambah bila safe area bawah lebih besar.
    final extra = bottomInset > 21 ? bottomInset - 21 : 0.0;
    return SizedBox(
      height: barHeight + overhang + extra,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          // Posisi ikon mengikuti Figma: x = 56, 131, 206, 281, 356 dari lebar 402.
          double centerX(int i) => w * (56 + i * 75) / 402;
          final activeX = centerX(index);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                top: overhang,
                child: const ColoredBox(color: AppColors.nav),
              ),
              // Lekukan hitam di belakang tombol aktif.
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: activeX - 40,
                top: overhang - 14,
                child: Container(
                  width: 80,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
                  ),
                ),
              ),
              for (var i = 0; i < _items.length; i++)
                if (i != index)
                  Positioned(
                    left: centerX(i) - 24,
                    top: overhang + 16,
                    child: Semantics(
                      button: true,
                      label: _items[i].label,
                      child: InkResponse(
                        onTap: () => onTap(i),
                        radius: 28,
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(_items[i].icon, color: const Color(0xFF8E8E93), size: 28),
                        ),
                      ),
                    ),
                  ),
              // Tombol kuning aktif.
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                left: activeX - 26,
                top: overhang - 12,
                child: Semantics(
                  button: true,
                  selected: true,
                  label: index == MainShellState.fitConnect ? 'Buat post' : _items[index].label,
                  child: GestureDetector(
                    onTap: onBubbleTap,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: AppColors.button,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_items[index].activeIcon, color: Colors.white, size: 28),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}
