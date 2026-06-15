// lib/core/errors/exceptions.dart
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  ServerException({required this.message, this.statusCode});
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'Tidak ada koneksi internet.']);
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException([this.message = 'Koneksi timeout.']);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Gagal mengakses cache.']);
}

class NotFoundException implements Exception {
  final String message;
  NotFoundException([this.message = 'Data tidak ditemukan.']);
}