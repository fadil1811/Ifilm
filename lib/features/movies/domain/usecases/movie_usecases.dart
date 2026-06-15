// lib/features/movies/domain/usecases/movie_usecases.dart
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/movie_entity.dart';
import '../repositories/movie_repository.dart';

class GetPopularMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetPopularMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getPopularMovies(page: params.page);
  }
}

class GetTopRatedMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetTopRatedMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getTopRatedMovies(page: params.page);
  }
}

class GetUpcomingMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetUpcomingMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getUpcomingMovies(page: params.page);
  }
}

class GetNowPlayingMovies implements UseCase<MovieListResult, PaginationParams> {
  final MovieRepository repository;
  GetNowPlayingMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(PaginationParams params) {
    return repository.getNowPlayingMovies(page: params.page);
  }
}

class GetMovieDetail implements UseCase<MovieDetailEntity, MovieIdParams> {
  final MovieRepository repository;
  GetMovieDetail(this.repository);

  @override
  Future<Either<Failure, MovieDetailEntity>> call(MovieIdParams params) {
    return repository.getMovieDetail(params.movieId);
  }
}

class GetGenres implements UseCase<List<GenreEntity>, NoParams> {
  final MovieRepository repository;
  GetGenres(this.repository);

  @override
  Future<Either<Failure, List<GenreEntity>>> call(NoParams params) {
    return repository.getGenres();
  }
}

class SearchMovies implements UseCase<MovieListResult, SearchParams> {
  final MovieRepository repository;
  SearchMovies(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(SearchParams params) {
    return repository.searchMovies(query: params.query, page: params.page);
  }
}

class GetMoviesByGenre implements UseCase<MovieListResult, GenreFilterParams> {
  final MovieRepository repository;
  GetMoviesByGenre(this.repository);

  @override
  Future<Either<Failure, MovieListResult>> call(GenreFilterParams params) {
    return repository.getMoviesByGenre(genreIds: params.genreIds, page: params.page);
  }
}
