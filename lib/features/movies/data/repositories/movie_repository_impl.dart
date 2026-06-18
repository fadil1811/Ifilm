// lib/features/movies/data/repositories/movie_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/movie_entity.dart';
import '../../domain/repositories/movie_repository.dart';
import '../datasources/movie_remote_datasource.dart';

class MovieRepositoryImpl implements MovieRepository {
  final MovieRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  MovieRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, MovieListResult>> getAllMovies({int page = 1, int? year}) async {
    return _safeApiCall(() async {
      final result = await remoteDataSource.getAllMovies(page: page, year: year);
      return result.toEntity();
    });
  }

  @override
  Future<Either<Failure, MovieListResult>> getPopularMovies({int page = 1, int? year}) async {
    return _safeApiCall(() async {
      final result = await remoteDataSource.getPopularMovies(page: page, year: year);
      return result.toEntity();
    });
  }

  @override
  Future<Either<Failure, MovieListResult>> getTopRatedMovies({int page = 1, int? year}) async {
    return _safeApiCall(() async {
      final result = await remoteDataSource.getTopRatedMovies(page: page, year: year);
      return result.toEntity();
    });
  }

  @override
  Future<Either<Failure, MovieListResult>> getUpcomingMovies({int page = 1, int? year}) async {
    return _safeApiCall(() async {
      final result = await remoteDataSource.getUpcomingMovies(page: page, year: year);
      return result.toEntity();
    });
  }

  @override
  Future<Either<Failure, MovieListResult>> getNowPlayingMovies({int page = 1, int? year}) async {
    return _safeApiCall(() async {
      final result = await remoteDataSource.getNowPlayingMovies(page: page, year: year);
      return result.toEntity();
    });
  }

  @override
  Future<Either<Failure, MovieDetailEntity>> getMovieDetail(int movieId) async {
    return _safeApiCall(() async {
      return remoteDataSource.getMovieDetail(movieId);
    });
  }

  @override
  Future<Either<Failure, List<GenreEntity>>> getGenres() async {
    return _safeApiCall(() async {
      return remoteDataSource.getGenres();
    });
  }

  @override
  Future<Either<Failure, MovieListResult>> getMoviesByGenre({
    required List<int> genreIds,
    int page = 1,
  }) async {
    return _safeApiCall(() async {
      final result = await remoteDataSource.getMoviesByGenre(
        genreIds: genreIds,
        page: page,
      );
      return result.toEntity();
    });
  }

  @override
  Future<Either<Failure, MovieListResult>> searchMovies({
    required String query,
    int page = 1,
  }) async {
    return _safeApiCall(() async {
      final result = await remoteDataSource.searchMovies(query: query, page: page);
      return result.toEntity();
    });
  }

  Future<Either<Failure, T>> _safeApiCall<T>(Future<T> Function() call) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final result = await call();
      return Right(result);
    } on NetworkException {
      return const Left(NetworkFailure());
    } on TimeoutException {
      return const Left(TimeoutFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}