// test/features/movies/data/movie_repository_impl_test.dart
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ifilm/core/errors/exceptions.dart';
import 'package:ifilm/core/errors/failures.dart';
import 'package:ifilm/core/network/network_info.dart';
import 'package:ifilm/features/movies/data/datasources/movie_remote_datasource.dart';
import 'package:ifilm/features/movies/data/models/movie_model.dart';
import 'package:ifilm/features/movies/data/repositories/movie_repository_impl.dart';

class MockRemoteDataSource extends Mock implements MovieRemoteDataSource {}
class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late MovieRepositoryImpl repository;
  late MockRemoteDataSource mockRemote;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockRemote = MockRemoteDataSource();
    mockNetworkInfo = MockNetworkInfo();
    repository = MovieRepositoryImpl(
      remoteDataSource: mockRemote,
      networkInfo: mockNetworkInfo,
    );
  });

  final tModel = MovieListResultModel(
    movies: [
      MovieModel(
        id: 1,
        title: 'Film Test',
        voteAverage: 8.0,
        voteCount: 500,
        genreIds: const [28],
        adult: false,
        popularity: 90.0,
      ),
    ],
    page: 1,
    totalPages: 5,
    totalResults: 100,
  );

  group('getPopularMovies', () {
    test('harus mengembalikan data saat ada koneksi internet', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.getPopularMovies(page: 1))
          .thenAnswer((_) async => tModel);

      final result = await repository.getPopularMovies(page: 1);

      expect(result, Right(tModel.toEntity()));
      verify(() => mockRemote.getPopularMovies(page: 1)).called(1);
    });

    test('harus mengembalikan NetworkFailure saat tidak ada koneksi', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.getPopularMovies(page: 1);

      expect(result, const Left(NetworkFailure()));
      verifyNever(() => mockRemote.getPopularMovies(page: any(named: 'page')));
    });

    test('harus mengembalikan ServerFailure saat remote melempar ServerException', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.getPopularMovies(page: 1))
          .thenThrow(ServerException(message: 'Server error', statusCode: 500));

      final result = await repository.getPopularMovies(page: 1);

      expect(result, isA<Left<Failure, dynamic>>());
      final failure = (result as Left).value as ServerFailure;
      expect(failure.message, 'Server error');
    });

    test('harus mengembalikan TimeoutFailure saat terjadi timeout', () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockRemote.getPopularMovies(page: 1))
          .thenThrow(TimeoutException());

      final result = await repository.getPopularMovies(page: 1);

      expect(result, isA<Left<TimeoutFailure, dynamic>>());
    });
  });
}