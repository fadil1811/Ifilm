// test/features/movies/domain/usecases/get_popular_movies_test.dart
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ifilm/core/errors/failures.dart';
import 'package:ifilm/core/utils/usecase.dart';
import 'package:ifilm/features/movies/domain/entities/movie_entity.dart';
import 'package:ifilm/features/movies/domain/repositories/movie_repository.dart';
import 'package:ifilm/features/movies/domain/usecases/movie_usecases.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late GetPopularMovies usecase;
  late MockMovieRepository mockRepository;

  setUp(() {
    mockRepository = MockMovieRepository();
    usecase = GetPopularMovies(mockRepository);
  });

  final tMovieListResult = MovieListResult(
    movies: [
      const MovieEntity(
        id: 1,
        title: 'Film Test',
        voteAverage: 8.5,
        voteCount: 1000,
        genreIds: [28, 12],
        adult: false,
        popularity: 100.0,
      ),
    ],
    page: 1,
    totalPages: 10,
    totalResults: 200,
  );

  group('GetPopularMovies', () {
    test('harus mengembalikan daftar film saat repository berhasil', () async {
      when(() => mockRepository.getPopularMovies(page: 1))
          .thenAnswer((_) async => Right(tMovieListResult));

      final result = await usecase(const PaginationParams(page: 1));

      expect(result, Right(tMovieListResult));
      verify(() => mockRepository.getPopularMovies(page: 1)).called(1);
      verifyNoMoreInteractions(mockRepository);
    });

    test('harus mengembalikan ServerFailure saat terjadi error server', () async {
      when(() => mockRepository.getPopularMovies(page: 1))
          .thenAnswer((_) async => const Left(ServerFailure('Terjadi kesalahan server')));

      final result = await usecase(const PaginationParams(page: 1));

      expect(result, const Left(ServerFailure('Terjadi kesalahan server')));
      verify(() => mockRepository.getPopularMovies(page: 1)).called(1);
    });

    test('harus mengembalikan NetworkFailure saat tidak ada koneksi', () async {
      when(() => mockRepository.getPopularMovies(page: 1))
          .thenAnswer((_) async => const Left(NetworkFailure()));

      final result = await usecase(const PaginationParams(page: 1));

      expect(result, isA<Left<NetworkFailure, MovieListResult>>());
    });
  });
}