// lib/core/utils/helpers.dart
import 'package:intl/intl.dart';

class AppHelpers {
  AppHelpers._();

  /// Format tanggal dari string YYYY-MM-DD ke DD MMMM YYYY
  static String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'Tidak diketahui';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return dateString;
    }
  }

  /// Ambil tahun dari string tanggal
  static String getYear(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      return dateString.substring(0, 4);
    } catch (_) {
      return '';
    }
  }

  /// Format durasi dari menit ke jam dan menit
  static String formatRuntime(int? minutes) {
    if (minutes == null || minutes == 0) return 'Tidak diketahui';
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}j';
    return '${hours}j ${mins}m';
  }

  /// Format rating ke 1 desimal
  static String formatRating(double? rating) {
    if (rating == null) return '0.0';
    return rating.toStringAsFixed(1);
  }

  /// Format angka vote
  static String formatVoteCount(int? count) {
    if (count == null) return '0';
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }

  /// Kode bahasa ke nama bahasa
  static String languageName(String? code) {
    const languages = {
      'en': 'Inggris',
      'id': 'Indonesia',
      'ja': 'Jepang',
      'ko': 'Korea',
      'zh': 'Mandarin',
      'fr': 'Prancis',
      'de': 'Jerman',
      'es': 'Spanyol',
      'it': 'Italia',
      'pt': 'Portugis',
      'hi': 'Hindi',
      'th': 'Thailand',
    };
    return languages[code] ?? code?.toUpperCase() ?? 'Tidak diketahui';
  }
}