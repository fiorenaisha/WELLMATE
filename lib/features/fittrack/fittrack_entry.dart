import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/fittrack_provider.dart';
import 'fittrackscreen.dart';

// Pintu masuk setelah login: memuat progres user dari Supabase,
// lalu menampilkan halaman FitTrack.
class FitTrackEntry extends StatefulWidget {
  const FitTrackEntry({super.key});

  @override
  State<FitTrackEntry> createState() => _FitTrackEntryState();
}

class _FitTrackEntryState extends State<FitTrackEntry> {
  @override
  void initState() {
    super.initState();
    // Dijalankan setiap kali user berhasil login atau membuka app dengan session aktif
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FitTrackProvider>().loadUserProgress();
    });
  }

  @override
  Widget build(BuildContext context) => const FitTrackScreen();
}