// lib/core/utils/usecase.dart
import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

class NoParams {
  const NoParams();
}

class PaginationParams {
  final int page;
  final int? year;
  const PaginationParams({this.page = 1, this.year});
}

class MovieIdParams {
  final int movieId;
  const MovieIdParams(this.movieId);
}

class SearchParams {
  final String query;
  final int page;
  const SearchParams({required this.query, this.page = 1});
}

class GenreFilterParams {
  final List<int> genreIds;
  final int page;
  const GenreFilterParams({required this.genreIds, this.page = 1});
}