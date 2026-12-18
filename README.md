# WellMate

Proyek Kelompok 3 — Teknologi Berkembang D

## Anggota Kelompok

| No | Nama | NRP | GitHub |
|----|------|-----|--------|
| 1 | Audrey Sophia | 5026241014 | [@audreysophia](https://github.com/audreysophia) |
| 2 | Hilman Azizan | 5026241062 | [@HilmanAzizanWibawa](https://github.com/HilmanAzizanWibawa) |
| 3 | Tessalonika S. | 5026241137 | [@tessasamosir](https://github.com/tessasamosir) |
| 4 | Athaya Hafidz | 5026241173 | [@AthayaHafidz](https://github.com/AthayaHafidz) |
| 5 | Christabel A. | 5026241016 | [@christabelarrowinaa](https://github.com/christabelarrowinaa) |
| 6 | Fiorena Aisha | 5026241089 | [@fiorenaisha](https://github.com/fiorenaisha) |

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
Splash → Welcome ─┬─ Get Started → Onboarding (14 langkah) → Your plan is ready! → Sign up with e-mail → Home (atau verifikasi e-mail, sesuai pengaturan Supabase)
                  └─ Log in ───────────────────────────────────────────────────────────────────────────→ Home

Home ─ FitConnect ─ FitTrack ─ NutriFit ─ Profile   (navbar 5 tab; di tab FitConnect tombol kuning = "+" buat post)
```

| Modul | Layar |
|---|---|
| Auth & Onboarding | Splash animasi, Welcome, kuesioner (gender, umur, tinggi, berat, goal, fokus, level aktif, motivasi, tempat, komitmen, nama, hari latihan), Plan ready + sheet daftar, Login, Register, konfirmasi e-mail jika diwajibkan oleh pengaturan Supabase |
| Home | Active streak, Completed exercises, Burned kcal, Weekly Schedule, Today's Activity, Simple fit challenges |
| FitTrack | Kategori (Strength / Cardio / Challenge), grafik Weight, Workouts, daftar program, detail program (Fitness Tools sheet, warmup), player (Get Ready → hitung mundur → Rest, pause, skip, konfirmasi keluar), Workout Completed, Day Streak (Share) |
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
  images/                   gambar yang diekspor dari Figma, termasuk aset latihan
  fonts/                    Montserrat & Inter (lisensi OFL, ikut di folder)
```

State memakai `ChangeNotifier` bawaan Flutter (`AuthStore`, `ActivityStore`, `ChallengeStore`,
`SocialStore`) yang disediakan lewat `AppScope`, sehingga tidak butuh paket state management tambahan.

## Data

Supabase digunakan untuk autentikasi akun. Saat pendaftaran, aplikasi membuat akun melalui Supabase Auth
dan mengirim data onboarding sebagai metadata pengguna. Saat login, aplikasi memverifikasi email dan
password melalui Supabase Auth dan memulihkan sesi. Kode aplikasi tidak melakukan query langsung ke
tabel database; pengisian tabel oleh trigger di sisi Supabase bergantung pada konfigurasi backend.
Repository ini tidak menyertakan berkas migration SQL.

| Data | Disimpan di |
|---|---|
| Akun (email/password dan sesi autentikasi) | Supabase Auth |
| Jawaban onboarding | Metadata pengguna Supabase Auth; profil juga dibaca dari metadata dan cache lokal |
| Perubahan profil setelah daftar (termasuk nama, data tubuh, goal, dan foto profil) | Cache lokal (`shared_preferences`); belum disinkronkan ke tabel profil |
| Riwayat latihan, streak, kalori, berat badan | Perangkat (`shared_preferences`), per pengguna |
| Progres challenge & check-in | Perangkat (`shared_preferences`), per pengguna |
| Exercise Packs, preferensi Reminders, Sound | Perangkat (`shared_preferences`), per pengguna |
| Program latihan, resep | Data bawaan di kode (`workout_catalog.dart`, `recipes.dart`) |
| FitConnect (post, komunitas, like/follow, chat) | Memori aplikasi (hilang saat aplikasi ditutup) |

Operasi akun `register` dan `login` sudah memakai Supabase Auth. Sinkronisasi data profil, latihan,
challenge, pengaturan, serta FitConnect ke tabel Supabase belum diterapkan.

## Keterbatasan versi ini

- Login/Register memakai Supabase Auth. Data perubahan profil masih disimpan lokal; penghapusan akun Supabase belum diimplementasikan.
- Continue with Apple/Google/Facebook menampilkan pesan "belum tersedia". Jika konfirmasi e-mail diaktifkan pada Supabase, pengguna perlu memverifikasi alamat e-mail sebelum login.
- Reminders menyimpan hari & jam, tetapi belum menjadwalkan notifikasi sistem.
- Pesan suara & panggilan telepon di chat menampilkan pesan "belum tersedia".
- Figma hanya punya 3 foto gerakan (Arm Circles, Sumo Squat, Inchworm); gerakan lain memakai foto tersebut bergiliran di player, dan kotak abu-abu di daftar (sesuai desain).
- Beberapa resep memakai ulang foto makanan yang tersedia di Figma.
- Ikon navbar & kategori memakai Material Icons yang paling mirip (ikon vektor Figma tidak bisa diekspor dari lingkungan pengembangan).
- Daftar Cardio dan detail Iron Chair Challenge tidak ada di Figma; memakai layout Strength dan 30 Days Push Up.

## Riwayat tim

- **Christabel Arrowina** — mengembangkan UI FitTrack dan NutriFit pada branch `feature/fittrack-nutrifit`, termasuk halaman detail workout dan challenge. Ia juga menerapkan Provider dan menyesuaikan skema tabel Supabase. Perbaikan UX dikerjakan pada branch `feature/revisi-ux`, sedangkan perbaikan logo splash dan penyelesaian konflik merge dilakukan melalui `fix/splash-logo`.
- **Fiorena Aisha** — mengembangkan Login/Register dan autentikasi pada branch `feature/auth`, lalu melanjutkan integrasi autentikasi Supabase. Ia mengintegrasikan branch `feature/athaya-ui-home-profile` dan `feature/hilman-fitconnect-challenge` ke `integration/ui-supabase-clean`, serta mereview dan me-merge Pull Request ke `main`.
- **Athaya Hafidz** — membuat design system, komponen UI bersama, bottom navbar, Home, dan Profile pada branch `feature/athaya-ui-home-profile`. Ia menguji dan merapikan implementasi pada branch tersebut, memperbaiki navbar melalui Pull Request #8, serta menambahkan GIF gerakan pada Workout Player dan memperbaiki perpindahan tab navbar melalui Pull Request #9.
- **Hilman Azizan** — mengembangkan FitConnect, Challenge, dan Progress Tracking pada branch `feature/hilman-fitconnect-challenge`, termasuk alur post, komunitas, chat, join challenge, check-in, dan statistik.
- **Tessalonika Samosir** — merancang dan menguji operasi CRUD database Supabase melalui branch `feature/database-crud`, serta merevisi struktur database untuk kebutuhan data fitur aplikasi.
- **Audrey Sophia** — menyiapkan koneksi Supabase melalui branch `feature/supabase-connection` dan mengintegrasikan Supabase SDK melalui `supabase_service.dart`. Ia juga mengerjakan autentikasi, verifikasi email, session persistence, serta pengiriman metadata onboarding dan integrasi database trigger; perubahan autentikasi tersebut di-commit dan di-push ke branch `main` pada commit `4c6998a`.
