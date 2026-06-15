// lib/core/errors/failures.dart
import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Tidak ada koneksi internet. Periksa jaringan Anda.']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Koneksi timeout. Coba lagi nanti.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Terjadi kesalahan saat mengakses data lokal.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Data tidak ditemukan.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Terjadi kesalahan yang tidak diketahui.']);
}