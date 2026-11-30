// Validasi input form login dan register
class AuthValidators {
  // Minimal panjang password sesuai default Supabase
  static const int minPasswordLength = 6;

  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Masukkan nama.';
    if (name.length < 2) return 'Nama minimal 2 karakter.';
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Masukkan email.';
    if (!_emailRegex.hasMatch(email)) return 'Format email belum valid.';
    return null;
  }

  // Login hanya mengecek tidak kosong, aturan panjang ditentukan saat register
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Masukkan password.';
    return null;
  }

  static String? registerPassword(String? value) {
    if (value == null || value.isEmpty) return 'Masukkan password.';
    if (value.length < minPasswordLength) {
      return 'Password minimal $minPasswordLength karakter.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Masukkan ulang password.';
    if (value != password) return 'Kedua password harus sama.';
    return null;
  }
}
