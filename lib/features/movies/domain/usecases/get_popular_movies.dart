// lib/features/movies/domain/usecases/get_popular_movies.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/movie_entity.dart';
import '../repositories/movie_repository.dart';

class GetAllMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetAllMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getAllMovies(page: params.page, year: params.year);
  }
}

class GetPopularMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetPopularMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getPopularMovies(page: params.page, year: params.year);
  }
}

// lib/features/movies/domain/usecases/get_top_rated_movies.dart
class GetTopRatedMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetTopRatedMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getTopRatedMovies(page: params.page, year: params.year);
  }
}

// lib/features/movies/domain/usecases/get_upcoming_movies.dart
class GetUpcomingMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetUpcomingMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getUpcomingMovies(page: params.page, year: params.year);
  }
}

// lib/features/movies/domain/usecases/get_now_playing_movies.dart
class GetNowPlayingMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetNowPlayingMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getNowPlayingMovies(page: params.page, year: params.year);
  }
}

// lib/features/movies/domain/usecases/get_movie_detail.dart
class GetMovieDetail implements UseCase<MovieDetailEntity, MovieIdParams> {
  final MovieRepository repository;
  GetMovieDetail(this.repository);

  @override
  Future<Either<Failure, MovieDetailEntity>> call(MovieIdParams params) {
    return repository.getMovieDetail(params.movieId);
  }
}

// lib/features/movies/domain/usecases/get_genres.dart
class GetGenres implements UseCase<List<GenreEntity>, NoParams> {
  final MovieRepository repository;
  GetGenres(this.repository);

  @override
  Future<Either<Failure, List<GenreEntity>>> call(NoParams params) {
    return repository.getGenres();
  }
}

// lib/features/movies/domain/usecases/search_movies.dart
class SearchMovies implements UseCase<MovieListResult, SearchParams> {
  final MovieRepository repository;
  SearchMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(SearchParams params) {
    return repository.searchMovies(query: params.query, page: params.page);
  }
}

// lib/features/movies/domain/usecases/get_movies_by_genre.dart
class GetMoviesByGenre implements UseCase<MovieListResult, GenreFilterParams> {
  final MovieRepository repository;
  GetMoviesByGenre(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(GenreFilterParams params) {
    return repository.getMoviesByGenre(genreIds: params.genreIds, page: params.page);
  }
}