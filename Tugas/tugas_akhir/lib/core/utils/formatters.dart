import 'package:intl/intl.dart';

/// Format tanggal & waktu berbahasa Indonesia.
/// Pastikan `initializeDateFormatting('id_ID')` sudah dipanggil di main().
abstract final class AppFormatters {
  static const _locale = 'id_ID';

  /// 01 Desember 2026
  static String date(DateTime d) =>
      DateFormat('dd MMMM yyyy', _locale).format(d);

  /// 19/06/2026
  static String shortDate(DateTime d) =>
      DateFormat('dd/MM/yyyy', _locale).format(d);

  /// 20.00 WITA
  static String time(DateTime d) =>
      '${DateFormat('HH.mm', _locale).format(d)} WITA';

  /// 9.00 (tanpa zona, untuk linimasa)
  static String compactTime(DateTime d) =>
      DateFormat('H.mm', _locale).format(d);

  /// Sen, Sel, Rab, ...
  static String dayShort(DateTime d) => DateFormat('E', _locale).format(d);

  /// Senin, Selasa, ...
  static String dayLong(DateTime d) => DateFormat('EEEE', _locale).format(d);

  /// "2 menit lalu", "3 jam lalu", dst.
  static String relative(DateTime d, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(d);
    if (diff.isNegative || diff.inMinutes < 1) return 'baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return date(d);
  }

  /// Versi singkat untuk kartu progres: "baru", "2 mnt", "3 jam", "2 hr".
  static String relativeShort(DateTime d, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(d);
    if (diff.isNegative || diff.inMinutes < 1) return 'baru';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt';
    if (diff.inHours < 24) return '${diff.inHours} jam';
    return '${diff.inDays} hr';
  }

  /// "75%"
  static String percent(double value) =>
      '${(value.clamp(0, 1) * 100).round()}%';
}

extension DateOnly on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;
}
