import 'package:creaflow/core/utils/app_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppResult', () {
    test('AppSuccess menyimpan data dan status isSuccess true', () {
      const result = AppSuccess<int>(42);

      expect(result.data, 42);
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
    });

    test('AppFailure menyimpan message dan code opsional', () {
      const withoutCode = AppFailure<String>('Terjadi kesalahan');
      const withCode = AppFailure<String>('Email dipakai', code: 'email-in-use');

      expect(withoutCode.message, 'Terjadi kesalahan');
      expect(withoutCode.code, isNull);
      expect(withoutCode.isSuccess, isFalse);
      expect(withoutCode.isFailure, isTrue);

      expect(withCode.message, 'Email dipakai');
      expect(withCode.code, 'email-in-use');
      expect(withCode.isFailure, isTrue);
    });

    test('mendukung pattern matching switch secara exhaustive', () {
      String describe(AppResult<String> result) => switch (result) {
        AppSuccess(:final data) => 'ok:$data',
        AppFailure(:final message, :final code) => 'err:$message:${code ?? '-'}',
      };

      expect(describe(const AppSuccess('berhasil')), 'ok:berhasil');
      expect(
        describe(const AppFailure('gagal', code: 'E01')),
        'err:gagal:E01',
      );
      expect(describe(const AppFailure('gagal')), 'err:gagal:-');
    });
  });
}
