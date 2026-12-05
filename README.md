# WellMate

Aplikasi mobile gaya hidup sehat untuk mahasiswa — **FitTrack** (latihan, challenge, progres),
**NutriFit** (resep sesuai budget), dan **FitConnect** (FYP, komunitas, teman & chat).
Desain mengacu ke Figma section **"HASIL AKHIR"** (layar 402×874).

Target platform: **Android & iOS**.

## Menjalankan

```bash
flutter pub get
flutter run
```

Pengujian:

```bash
flutter analyze
flutter test
```

## Alur aplikasi

```
Splash → Welcome ─┬─ Get Started → Onboarding (14 langkah) → Your plan is ready! → Sign up with e-mail → Home
                  └─ Log in ───────────────────────────────────────────────────────────────────────────→ Home

Home ─ FitConnect ─ FitTrack ─ NutriFit ─ Profile   (navbar 5 tab; di tab FitConnect tombol kuning = "+" buat post)
```

| Modul | Layar |
|---|---|
| Auth & Onboarding | Splash animasi, Welcome, kuesioner (gender, umur, tinggi, berat, goal, fokus, level aktif, motivasi, tempat, komitmen, nama, hari latihan), Plan ready + sheet daftar, Login, Register |
| Home | Active streak, Completed exercises, Burned kcal, Weekly Schedule, Today's Activity, Simple fit challenges |
| FitTrack | Kategori (Strength / Cardio / Challange), grafik Weight, Workouts, daftar program, detail program (Fitness Tools sheet, warmup), player (Get Ready → hitung mundur → Rest, pause, skip, konfirmasi keluar), Workout Completed, Day Streak (Share) |
| Challenge | Daftar, detail, Join → Yey!, check-in harian (hitung repetisi / input), Check-in Succed, progres & statistik |
| FitConnect | For Your Page (follow, like, rekomendasi komunitas & orang), Community (post komunitas + balasan, chat komunitas), Friends (chat), Create post (foto, caption, audio, lokasi; ke FYP / komunitas / teman), loading post → "You just posted", People (search), Community list & profil, profil pengguna |
| NutriFit | Beranda (Free to Try, Top Categories, Breakfast/Launch/Dinner/Salad), Filter (Budget + jenis makanan), daftar kategori + empty state, detail resep (Ingredients / Preparation) |
| Profile | Statistik total, Edit Profile (nama, gender, birthday, tinggi, berat, goal, foto, delete account), Exercise Packs, Reminders, Sound, Stats (grafik berat & workout), Log Out, Rate the App, Follow Us |

## Struktur

```
lib/
  main.dart                 inisialisasi (Supabase, penyimpanan lokal, store)
  app/                      MaterialApp + AppScope (akses store dari widget)
  core/                     tema (warna, tipografi), aset, widget bersama, penyimpanan
  services/                 SupabaseService (dari tim)
  features/
    auth/        data/ presentation/
    home/
    shell/                  navbar 5 tab
    fittrack/    data/ presentation/   (fittrackscreen.dart dari tim)
    challenge/   data/ presentation/
    fitconnect/  data/ presentation/
    nutrifit/    data/ presentation/
    profile/     presentation/
assets/
  images/                   40 gambar yang diekspor dari Figma
  fonts/                    Montserrat & Inter (lisensi OFL, ikut di folder)
```

State memakai `ChangeNotifier` bawaan Flutter (`AuthStore`, `ActivityStore`, `ChallengeStore`,
`SocialStore`) yang disediakan lewat `AppScope`, sehingga tidak butuh paket state management tambahan.

## Data

**Supabase tidak diubah.** Aplikasi hanya menjalankan `SupabaseService.initialize()` yang sudah ada;
tidak ada tabel yang dibaca/ditulis dan tidak ada migration.

| Data | Disimpan di |
|---|---|
| Akun (email + hash password), profil & jawaban onboarding | Perangkat (`shared_preferences`) |
| Riwayat latihan, streak, kalori, berat badan | Perangkat |
| Progres challenge & check-in | Perangkat |
| Exercise Packs, Reminders, Sound | Perangkat |
| Program latihan, resep | Data bawaan di kode (`workout_catalog.dart`, `recipes.dart`) |
| FitConnect (post, komunitas, chat) | Memori (hilang saat aplikasi ditutup) |

Untuk pindah ke Supabase nanti: buat implementasi baru untuk store yang sama (method `register`, `login`,
`addWorkout`, `checkIn`, `createPost`, dst.) — layar tidak perlu diubah.

## Keterbatasan versi ini

- Login/Register memakai akun lokal di perangkat; Continue with Apple/Google/Facebook menampilkan pesan "belum tersedia".
- Reminders menyimpan hari & jam, tetapi belum menjadwalkan notifikasi sistem.
- Pesan suara & panggilan telepon di chat menampilkan pesan "belum tersedia".
- Figma hanya punya 3 foto gerakan (Arm Circles, Sumo Squat, Inchworm); gerakan lain memakai foto tersebut bergiliran di player, dan kotak abu-abu di daftar (sesuai desain).
- Beberapa resep memakai ulang foto makanan yang tersedia di Figma.
- Ikon navbar & kategori memakai Material Icons yang paling mirip (ikon vektor Figma tidak bisa diekspor dari lingkungan pengembangan).
- Daftar Cardio dan detail Iron Chair Challenge tidak ada di Figma; memakai layout Strength dan 30 Days Push Up.

## Riwayat tim

- `feature/auth` (FUJITSU): Welcome & form auth — validasi email/password dipakai ulang di `auth_form.dart`.
- `feature/fittrack-nutrifit` (Christabel Arrowina): FitTrack, `SupabaseService`, `AppScrollBehavior` — dipertahankan dan disesuaikan ke Figma.
- `feature/wellmate-app`: penggabungan kedua branch + implementasi seluruh modul.
