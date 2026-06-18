// lib/features/movies/domain/repositories/movie_repository.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/movie_entity.dart';

abstract class MovieRepository {
  Future<Either<Failure, MovieListResult>> getAllMovies({int page = 1, int? year});
  Future<Either<Failure, MovieListResult>> getPopularMovies({int page = 1, int? year});
  Future<Either<Failure, MovieListResult>> getTopRatedMovies({int page = 1, int? year});
  Future<Either<Failure, MovieListResult>> getUpcomingMovies({int page = 1, int? year});
  Future<Either<Failure, MovieListResult>> getNowPlayingMovies({int page = 1, int? year});
  Future<Either<Failure, MovieDetailEntity>> getMovieDetail(int movieId);
  Future<Either<Failure, List<GenreEntity>>> getGenres();
  Future<Either<Failure, MovieListResult>> getMoviesByGenre({
    required List<int> genreIds,
    int page = 1,
  });
  Future<Either<Failure, MovieListResult>> searchMovies({
    required String query,
    int page = 1,
  });
}