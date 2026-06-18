// lib/features/movies/presentation/bloc/movies_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/movie_entity.dart';
import '../../domain/usecases/movie_usecases.dart';
import '../../../../core/utils/usecase.dart';
import '../../../../core/utils/helpers.dart';

// ============ EVENTS ============

abstract class MoviesEvent extends Equatable {
  const MoviesEvent();
  @override
  List<Object?> get props => [];
}

class LoadAllMovies extends MoviesEvent {
  final int page;
  final int? year;
  const LoadAllMovies({this.page = 1, this.year});
  @override
  List<Object?> get props => [page, year];
}

class LoadPopularMovies extends MoviesEvent {
  final int page;
  final int? year;
  const LoadPopularMovies({this.page = 1, this.year});
  @override
  List<Object?> get props => [page, year];
}

class LoadTopRatedMovies extends MoviesEvent {
  final int page;
  final int? year;
  const LoadTopRatedMovies({this.page = 1, this.year});
  @override
  List<Object?> get props => [page, year];
}

class LoadUpcomingMovies extends MoviesEvent {
  final int page;
  final int? year;
  const LoadUpcomingMovies({this.page = 1, this.year});
  @override
  List<Object?> get props => [page, year];
}

class LoadNowPlayingMovies extends MoviesEvent {
  final int page;
  final int? year;
  const LoadNowPlayingMovies({this.page = 1, this.year});
  @override
  List<Object?> get props => [page, year];
}

class LoadMoreMovies extends MoviesEvent {
  final String category;
  const LoadMoreMovies(this.category);
  @override
  List<Object?> get props => [category];
}

class RefreshMovies extends MoviesEvent {
  final String category;
  const RefreshMovies(this.category);
  @override
  List<Object?> get props => [category];
}

// ============ STATES ============

abstract class MoviesState extends Equatable {
  const MoviesState();
  @override
  List<Object?> get props => [];
}

class MoviesInitial extends MoviesState {}

class MoviesLoading extends MoviesState {}

class MoviesLoaded extends MoviesState {
  final List<MovieEntity> movies;
  final int currentPage;
  final int totalPages;
  final bool isLoadingMore;

  const MoviesLoaded({
    required this.movies,
    required this.currentPage,
    required this.totalPages,
    this.isLoadingMore = false,
  });

  MoviesLoaded copyWith({
    List<MovieEntity>? movies,
    int? currentPage,
    int? totalPages,
    bool? isLoadingMore,
  }) =>
      MoviesLoaded(
        movies: movies ?? this.movies,
        currentPage: currentPage ?? this.currentPage,
        totalPages: totalPages ?? this.totalPages,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      );

  bool get hasReachedMax => currentPage >= totalPages;

  @override
  List<Object?> get props => [movies, currentPage, totalPages, isLoadingMore];
}

class MoviesError extends MoviesState {
  final String message;
  const MoviesError(this.message);
  @override
  List<Object?> get props => [message];
}

// ============ BLOC ============

class AllMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetAllMovies getAllMovies;
  int? currentYear;

  AllMoviesBloc(this.getAllMovies) : super(MoviesInitial()) {
    on<LoadAllMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
    on<RefreshMovies>(_onRefresh);
  }

  Future<void> _onLoad(LoadAllMovies event, Emitter<MoviesState> emit) async {
    currentYear = event.year;
    emit(MoviesLoading());
    final result = await getAllMovies(PaginationParams(page: event.page, year: currentYear));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(MoviesLoaded(
          movies: filtered,
          currentPage: data.page,
          totalPages: data.totalPages,
        ));
      },
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getAllMovies(PaginationParams(page: currentState.currentPage + 1, year: currentYear));
    result.fold(
      (failure) => emit(currentState.copyWith(isLoadingMore: false)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(currentState.copyWith(
          movies: [...currentState.movies, ...filtered],
          currentPage: data.page,
          totalPages: data.totalPages,
          isLoadingMore: false,
        ));
      },
    );
  }

  Future<void> _onRefresh(RefreshMovies event, Emitter<MoviesState> emit) async {
    final result = await getAllMovies(PaginationParams(page: 1, year: currentYear));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(MoviesLoaded(
          movies: filtered,
          currentPage: data.page,
          totalPages: data.totalPages,
        ));
      },
    );
  }
}

class PopularMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetPopularMovies getPopularMovies;
  int? currentYear;

  PopularMoviesBloc(this.getPopularMovies) : super(MoviesInitial()) {
    on<LoadPopularMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
    on<RefreshMovies>(_onRefresh);
  }

  Future<void> _onLoad(LoadPopularMovies event, Emitter<MoviesState> emit) async {
    currentYear = event.year;
    emit(MoviesLoading());
    final result = await getPopularMovies(PaginationParams(page: event.page, year: currentYear));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(MoviesLoaded(
          movies: filtered,
          currentPage: data.page,
          totalPages: data.totalPages,
        ));
      },
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getPopularMovies(PaginationParams(page: currentState.currentPage + 1, year: currentYear));
    result.fold(
      (failure) => emit(currentState.copyWith(isLoadingMore: false)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(currentState.copyWith(
          movies: [...currentState.movies, ...filtered],
          currentPage: data.page,
          totalPages: data.totalPages,
          isLoadingMore: false,
        ));
      },
    );
  }

  Future<void> _onRefresh(RefreshMovies event, Emitter<MoviesState> emit) async {
    emit(MoviesLoading());
    final result = await getPopularMovies(PaginationParams(page: 1, year: currentYear));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(MoviesLoaded(
          movies: filtered,
          currentPage: data.page,
          totalPages: data.totalPages,
        ));
      },
    );
  }
}

// Similar bloc for Top Rated
class TopRatedMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetTopRatedMovies getTopRatedMovies;
  int? currentYear;

  TopRatedMoviesBloc(this.getTopRatedMovies) : super(MoviesInitial()) {
    on<LoadTopRatedMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
  }

  Future<void> _onLoad(LoadTopRatedMovies event, Emitter<MoviesState> emit) async {
    currentYear = event.year;
    emit(MoviesLoading());
    final result = await getTopRatedMovies(PaginationParams(page: event.page, year: currentYear));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(MoviesLoaded(
          movies: filtered,
          currentPage: data.page,
          totalPages: data.totalPages,
        ));
      },
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getTopRatedMovies(PaginationParams(page: currentState.currentPage + 1, year: currentYear));
    result.fold(
      (failure) => emit(currentState.copyWith(isLoadingMore: false)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(currentState.copyWith(
          movies: [...currentState.movies, ...filtered],
          currentPage: data.page,
          isLoadingMore: false,
        ));
      },
    );
  }
}

// Upcoming Movies Bloc
class UpcomingMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetUpcomingMovies getUpcomingMovies;
  int? currentYear;

  UpcomingMoviesBloc(this.getUpcomingMovies) : super(MoviesInitial()) {
    on<LoadUpcomingMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
  }

  Future<void> _onLoad(LoadUpcomingMovies event, Emitter<MoviesState> emit) async {
    currentYear = event.year;
    emit(MoviesLoading());
    final result = await getUpcomingMovies(PaginationParams(page: event.page, year: currentYear));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(MoviesLoaded(
          movies: filtered,
          currentPage: data.page,
          totalPages: data.totalPages,
        ));
      },
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getUpcomingMovies(PaginationParams(page: currentState.currentPage + 1, year: currentYear));
    result.fold(
      (failure) => emit(currentState.copyWith(isLoadingMore: false)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(currentState.copyWith(
          movies: [...currentState.movies, ...filtered],
          currentPage: data.page,
          isLoadingMore: false,
        ));
      },
    );
  }
}

// Now Playing Bloc
class NowPlayingMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetNowPlayingMovies getNowPlayingMovies;
  int? currentYear;

  NowPlayingMoviesBloc(this.getNowPlayingMovies) : super(MoviesInitial()) {
    on<LoadNowPlayingMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
  }

  Future<void> _onLoad(LoadNowPlayingMovies event, Emitter<MoviesState> emit) async {
    currentYear = event.year ?? currentYear;
    emit(MoviesLoading());
    final result = await getNowPlayingMovies(PaginationParams(page: event.page, year: currentYear));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) {
        final filtered = currentYear != null
            ? data.movies.where((m) => AppHelpers.getYear(m.releaseDate) == currentYear.toString()).toList()
            : data.movies;
        emit(MoviesLoaded(
          movies: filtered,
          currentPage: data.page,
          totalPages: data.totalPages,
        ));
      },
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getNowPlayingMovies(PaginationParams(page: currentState.currentPage + 1, year: currentYear));
    result.fold(
      (failure) => emit(currentState.copyWith(isLoadingMore: false)),
      (data) => emit(currentState.copyWith(
        movies: [...currentState.movies, ...data.movies],
        currentPage: data.page,
        isLoadingMore: false,
      )),
    );
  }
}