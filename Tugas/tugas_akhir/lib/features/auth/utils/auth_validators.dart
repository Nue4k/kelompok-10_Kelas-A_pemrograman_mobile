/// Aturan validasi form auth. Mengembalikan pesan error, atau null bila valid.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  static final _phone = RegExp(r'^0\d{8,14}$');

  static String? required(String value, String label) =>
      value.trim().isEmpty ? '$label wajib diisi' : null;

  static String? email(String value) {
    final email = value.trim();
    if (email.isEmpty) return 'Email wajib diisi';
    if (!_email.hasMatch(email)) return 'Format email tidak valid';
    return null;
  }

  static String? phone(String value) {
    final phone = value.trim();
    if (phone.isEmpty) return 'No telp wajib diisi';
    if (!_phone.hasMatch(phone)) {
      return 'No telp harus angka diawali 0, 9-15 digit';
    }
    return null;
  }

  static String? password(String value) {
    if (value.isEmpty) return 'Kata sandi wajib diisi';
    if (value.length < 8) return 'Kata sandi minimal 8 karakter';
    return null;
  }
}
