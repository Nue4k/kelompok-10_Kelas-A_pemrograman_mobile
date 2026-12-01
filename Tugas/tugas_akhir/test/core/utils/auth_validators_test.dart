import 'package:creaflow/features/auth/utils/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators.required', () {
    test('mengembalikan pesan error jika kosong atau hanya spasi', () {
      expect(AuthValidators.required('', 'Nama'), 'Nama wajib diisi');
      expect(AuthValidators.required('   ', 'Judul'), 'Judul wajib diisi');
    });

    test('mengembalikan null jika terisi', () {
      expect(AuthValidators.required('Nadia', 'Nama'), isNull);
      expect(AuthValidators.required('  Nadia  ', 'Nama'), isNull);
    });
  });

  group('AuthValidators.email', () {
    test('mengembalikan pesan wajib diisi jika kosong atau spasi', () {
      expect(AuthValidators.email(''), 'Email wajib diisi');
      expect(AuthValidators.email('   '), 'Email wajib diisi');
    });

    test('mengembalikan pesan format tidak valid untuk email salah', () {
      const invalidEmails = [
        'nadia',
        'nadia@',
        '@riceproject.id',
        'nadia@riceproject',
        'nadia rice@riceproject.id',
      ];
      for (final value in invalidEmails) {
        expect(
          AuthValidators.email(value),
          'Format email tidak valid',
          reason: 'Email "$value" seharusnya ditolak',
        );
      }
    });

    test('mengembalikan null untuk email valid termasuk dengan spasi tepi', () {
      expect(AuthValidators.email('nadia@riceproject.id'), isNull);
      expect(AuthValidators.email('  user.name+01@sub.domain.co.id  '), isNull);
    });
  });

  group('AuthValidators.phone', () {
    test('mengembalikan pesan wajib diisi jika kosong atau spasi', () {
      expect(AuthValidators.phone(''), 'No telp wajib diisi');
      expect(AuthValidators.phone('   '), 'No telp wajib diisi');
    });

    test('menolak format yang bukan angka diawali 0 dengan 9-15 digit', () {
      const invalidPhones = [
        '81234567890', // tidak diawali 0
        '+6281234567890', // awalan +62
        '08123456', // 8 digit (di bawah batas 9)
        '0123456789012345', // 16 digit (di atas batas 15)
        '0812-3456-789', // mengandung tanda hubung
        '0812345678a', // mengandung huruf
      ];
      for (final value in invalidPhones) {
        expect(
          AuthValidators.phone(value),
          'No telp harus angka diawali 0, 9-15 digit',
          reason: 'No telp "$value" seharusnya ditolak',
        );
      }
    });

    test('menerima nomor valid pada batas panjang 9-15 digit', () {
      expect(AuthValidators.phone('012345678'), isNull); // 9 digit
      expect(AuthValidators.phone('081234567890'), isNull); // 12 digit
      expect(AuthValidators.phone('012345678901234'), isNull); // 15 digit
      expect(AuthValidators.phone('  081234567890  '), isNull);
    });
  });

  group('AuthValidators.password', () {
    test('mengembalikan pesan wajib diisi jika kosong', () {
      expect(AuthValidators.password(''), 'Kata sandi wajib diisi');
    });

    test('mengembalikan pesan minimal 8 karakter jika kurang dari 8', () {
      expect(AuthValidators.password('1234567'), 'Kata sandi minimal 8 karakter');
      expect(AuthValidators.password('   '), 'Kata sandi minimal 8 karakter');
    });

    test('mengembalikan null jika panjang minimal 8 karakter', () {
      expect(AuthValidators.password('12345678'), isNull);
      expect(AuthValidators.password('rahasia123!'), isNull);
    });
  });
}
