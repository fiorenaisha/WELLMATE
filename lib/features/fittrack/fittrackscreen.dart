import 'package:flutter/material.dart';

// Layar utama Fit Track
class FitTrackScreen extends StatefulWidget {
  const FitTrackScreen({super.key});

  @override
  State<FitTrackScreen> createState() => _FitTrackScreenState();
}

class _FitTrackScreenState extends State<FitTrackScreen> {
  // Warna tema WellMate
  static const Color backgroundColor = Color(0xFF000000);
  static const Color cardColor = Color(0xFF161618);
  static const Color primaryColor = Color(0xFFFDB913);

  // Indeks navigasi yang aktif
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      extendBody: true,

      // Tombol aksi di bagian tengah
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        backgroundColor: primaryColor,
        elevation: 4,
        onPressed: () {
          // Aksi mulai latihan cepat
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Quick Workout Started!')),
          );
        },
        child: const Icon(
          Icons.track_changes,
          color: Colors.black,
          size: 30,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // Bar navigasi bawah dengan lekukan tengah
      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFF141416),
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        height: 65,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Menu navigasi kiri
            IconButton(
              icon: Icon(
                Icons.home_outlined,
                color: _currentIndex == 0 ? primaryColor : Colors.white60,
              ),
              onPressed: () => setState(() => _currentIndex = 0),
            ),
            IconButton(
              icon: Icon(
                Icons.smart_toy_outlined,
                color: _currentIndex == 1 ? primaryColor : Colors.white60,
              ),
              onPressed: () => setState(() => _currentIndex = 1),
            ),
            const SizedBox(width: 40), // Ruang kosong untuk tombol tengah
            // Menu navigasi kanan
            IconButton(
              icon: Icon(
                Icons.apple,
                color: _currentIndex == 2 ? primaryColor : Colors.white60,
              ),
              onPressed: () => setState(() => _currentIndex = 2),
            ),
            IconButton(
              icon: Icon(
                Icons.person_outline,
                color: _currentIndex == 3 ? primaryColor : Colors.white60,
              ),
              onPressed: () => setState(() => _currentIndex = 3),
            ),
          ],
        ),
      ),

      // Konten utama dengan efek pendaran di latar belakang
      body: Stack(
        children: [
          // Pendaran cahaya emas di pojok kanan atas
          Positioned(
            top: -60,
            right: -30,
            child: Container(
              width: 220,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primaryColor.withOpacity(0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Konten halaman yang dapat digulir
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // Judul header
                  const Text(
                    'Fit Track',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Kategori 1: Strength
                  _buildCategoryCard(
                    title: 'Strength',
                    imageUrl:
                        'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?auto=format&fit=crop&w=400&q=80',
                    fallbackIcon: Icons.fitness_center,
                  ),

                  // Kategori 2: Cardio
                  _buildCategoryCard(
                    title: 'Cardio',
                    imageUrl:
                        'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=400&q=80',
                    fallbackIcon: Icons.directions_run,
                  ),

                  // Kategori 3: Challange
                  _buildCategoryCard(
                    title: 'Challange',
                    imageUrl:
                        'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?auto=format&fit=crop&w=400&q=80',
                    fallbackIcon: Icons.sports_gymnastics,
                  ),

                  const SizedBox(height: 24),

                  // Judul bagian Weight
                  const Text(
                    'Weight',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Kartu grafik berat badan
                  Container(
                    height: 170,
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: CustomPaint(
                      painter: WeightChartPainter(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Judul bagian Workouts
                  const Text(
                    'Workouts',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Daftar program latihan
                  _buildWorkoutCard(
                    title: 'Full Body Strength',
                    category: 'Strength',
                    duration: '25 Min',
                    icon: Icons.fitness_center,
                  ),

                  _buildWorkoutCard(
                    title: 'Cardio Burn',
                    category: 'Cardio',
                    duration: '15 Min',
                    icon: Icons.local_fire_department,
                  ),

                  // Jarak bawah agar tidak tertutup bar navigasi
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Membuat kartu kategori dengan teks di kiri dan gambar di kanan
  Widget _buildCategoryCard({
    required String title,
    required String imageUrl,
    required IconData fallbackIcon,
  }) {
    return Container(
      height: 110,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Teks kategori di sisi kiri
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Gambar atlet di sisi kanan
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 150,
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Icon(fallbackIcon, color: primaryColor, size: 40),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Membuat baris latihan menggunakan ListTile
  Widget _buildWorkoutCard({
    required String title,
    required String category,
    required String duration,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF242426),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primaryColor, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          '$category • $duration',
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white38,
          size: 14,
        ),
        onTap: () {},
      ),
    );
  }
}

// Menggambar grafik kurva dan titik emas
class WeightChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Menggambar kurva lengkung
    final path = Path();
    path.moveTo(0, size.height * 0.45);
    path.quadraticBezierTo(size.width * 0.15, size.height * 0.55, size.width * 0.35, size.height * 0.35);
    path.quadraticBezierTo(size.width * 0.55, size.height * 0.15, size.width * 0.65, size.height * 0.70);
    path.quadraticBezierTo(size.width * 0.78, size.height * 0.88, size.width * 0.85, size.height * 0.35);
    path.quadraticBezierTo(size.width * 0.92, size.height * 0.15, size.width, size.height * 0.90);

    // 2. Mengisi warna gradasi di bawah kurva
    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFFFDB913).withOpacity(0.45),
          const Color(0xFFFDB913).withOpacity(0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // 3. Menggambar garis emas
    final linePaint = Paint()
      ..color = const Color(0xFFFDB913)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, linePaint);

    // 4. Menggambar titik-titik data
    final dotPaint = Paint()
      ..color = const Color(0xFFFFF2B2)
      ..style = PaintingStyle.fill;

    final dotPoints = [
      Offset(size.width * 0.05, size.height * 0.46),
      Offset(size.width * 0.20, size.height * 0.50),
      Offset(size.width * 0.35, size.height * 0.35),
      Offset(size.width * 0.50, size.height * 0.26),
      Offset(size.width * 0.65, size.height * 0.70),
      Offset(size.width * 0.76, size.height * 0.65),
      Offset(size.width * 0.85, size.height * 0.35),
      Offset(size.width * 0.97, size.height * 0.86),
    ];

    for (final point in dotPoints) {
      canvas.drawCircle(point, 3.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
