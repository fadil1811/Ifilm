// lib/features/movies/presentation/bloc/explore_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/movie_entity.dart';
import '../../domain/usecases/movie_usecases.dart';
import '../../../../core/utils/usecase.dart';

// ===== EVENTS =====
abstract class ExploreEvent extends Equatable {
  const ExploreEvent();
  @override
  List<Object?> get props => [];
}

class LoadGenresEvent extends ExploreEvent {}

class FilterByGenreEvent extends ExploreEvent {
  final List<int> genreIds;
  const FilterByGenreEvent({required this.genreIds});
  @override
  List<Object?> get props => [genreIds];
}

class LoadMoreExploreEvent extends ExploreEvent {
  final List<int> genreIds;
  const LoadMoreExploreEvent({required this.genreIds});
  @override
  List<Object?> get props => [genreIds];
}

// ===== STATES =====
abstract class ExploreState extends Equatable {
  const ExploreState();
  @override
  List<Object?> get props => [];
}

class ExploreInitial extends ExploreState {}
class GenresLoading extends ExploreState {}

class GenresLoaded extends ExploreState {
  final List<GenreEntity> genres;
  const GenresLoaded(this.genres);
  @override
  List<Object?> get props => [genres];
}

class ExploreMoviesLoading extends ExploreState {
  final List<GenreEntity> genres;
  const ExploreMoviesLoading(this.genres);
  @override
  List<Object?> get props => [genres];
}

class ExploreMoviesLoaded extends ExploreState {
  final List<GenreEntity> genres;
  final List<MovieEntity> movies;
  final int currentPage;
  final int totalPages;
  final bool isLoadingMore;

  const ExploreMoviesLoaded({
    required this.genres,
    required this.movies,
    required this.currentPage,
    required this.totalPages,
    this.isLoadingMore = false,
  });

  bool get hasReachedMax => currentPage >= totalPages;

  ExploreMoviesLoaded copyWith({
    List<MovieEntity>? movies,
    int? currentPage,
    int? totalPages,
    bool? isLoadingMore,
  }) =>
      ExploreMoviesLoaded(
        genres: genres,
        movies: movies ?? this.movies,
        currentPage: currentPage ?? this.currentPage,
        totalPages: totalPages ?? this.totalPages,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      );

  @override
  List<Object?> get props => [genres, movies, currentPage, totalPages, isLoadingMore];
}

class ExploreError extends ExploreState {
  final List<GenreEntity> genres;
  final String message;
  const ExploreError({required this.genres, required this.message});
  @override
  List<Object?> get props => [message];
}

// ===== BLOC =====
class ExploreBloc extends Bloc<ExploreEvent, ExploreState> {
  final GetGenres getGenres;
  final GetMoviesByGenre getMoviesByGenre;

  List<GenreEntity> _cachedGenres = [];

  ExploreBloc({required this.getGenres, required this.getMoviesByGenre})
      : super(ExploreInitial()) {
    on<LoadGenresEvent>(_onLoadGenres);
    on<FilterByGenreEvent>(_onFilterByGenre);
    on<LoadMoreExploreEvent>(_onLoadMore);
  }

  Future<void> _onLoadGenres(LoadGenresEvent event, Emitter<ExploreState> emit) async {
    emit(GenresLoading());
    final result = await getGenres(const NoParams());
    result.fold(
      (failure) => emit(ExploreError(genres: [], message: failure.message)),
      (genres) {
        _cachedGenres = genres;
        emit(GenresLoaded(genres));
      },
    );
  }

  Future<void> _onFilterByGenre(FilterByGenreEvent event, Emitter<ExploreState> emit) async {
    emit(ExploreMoviesLoading(_cachedGenres));
    final result = await getMoviesByGenre(
      GenreFilterParams(genreIds: event.genreIds),
    );
    result.fold(
      (failure) => emit(ExploreError(genres: _cachedGenres, message: failure.message)),
      (data) => emit(ExploreMoviesLoaded(
        genres: _cachedGenres,
        movies: data.movies,
        currentPage: data.page,
        totalPages: data.totalPages,
      )),
    );
  }

  Future<void> _onLoadMore(LoadMoreExploreEvent event, Emitter<ExploreState> emit) async {
    if (state is! ExploreMoviesLoaded) return;
    final current = state as ExploreMoviesLoaded;
    if (current.hasReachedMax || current.isLoadingMore) return;

    emit(current.copyWith(isLoadingMore: true));
    final result = await getMoviesByGenre(
      GenreFilterParams(genreIds: event.genreIds, page: current.currentPage + 1),
    );
    result.fold(
      (_) => emit(current.copyWith(isLoadingMore: false)),
      (data) => emit(current.copyWith(
        movies: [...current.movies, ...data.movies],
        currentPage: data.page,
        totalPages: data.totalPages,
        isLoadingMore: false,
      )),
    );
  }
}