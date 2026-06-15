// lib/features/movies/presentation/bloc/movies_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/movie_entity.dart';
import '../../domain/usecases/movie_usecases.dart';
import '../../../../core/utils/usecase.dart';

// ============ EVENTS ============

abstract class MoviesEvent extends Equatable {
  const MoviesEvent();
  @override
  List<Object?> get props => [];
}

class LoadPopularMovies extends MoviesEvent {
  final int page;
  const LoadPopularMovies({this.page = 1});
  @override
  List<Object?> get props => [page];
}

class LoadTopRatedMovies extends MoviesEvent {
  final int page;
  const LoadTopRatedMovies({this.page = 1});
  @override
  List<Object?> get props => [page];
}

class LoadUpcomingMovies extends MoviesEvent {
  final int page;
  const LoadUpcomingMovies({this.page = 1});
  @override
  List<Object?> get props => [page];
}

class LoadNowPlayingMovies extends MoviesEvent {
  final int page;
  const LoadNowPlayingMovies({this.page = 1});
  @override
  List<Object?> get props => [page];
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

class PopularMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetPopularMovies getPopularMovies;

  PopularMoviesBloc(this.getPopularMovies) : super(MoviesInitial()) {
    on<LoadPopularMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
    on<RefreshMovies>(_onRefresh);
  }

  Future<void> _onLoad(LoadPopularMovies event, Emitter<MoviesState> emit) async {
    emit(MoviesLoading());
    final result = await getPopularMovies(PaginationParams(page: event.page));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) => emit(MoviesLoaded(
        movies: data.movies,
        currentPage: data.page,
        totalPages: data.totalPages,
      )),
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getPopularMovies(PaginationParams(page: currentState.currentPage + 1));
    result.fold(
      (failure) => emit(currentState.copyWith(isLoadingMore: false)),
      (data) => emit(currentState.copyWith(
        movies: [...currentState.movies, ...data.movies],
        currentPage: data.page,
        totalPages: data.totalPages,
        isLoadingMore: false,
      )),
    );
  }

  Future<void> _onRefresh(RefreshMovies event, Emitter<MoviesState> emit) async {
    emit(MoviesLoading());
    final result = await getPopularMovies(const PaginationParams(page: 1));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) => emit(MoviesLoaded(
        movies: data.movies,
        currentPage: data.page,
        totalPages: data.totalPages,
      )),
    );
  }
}

// Similar bloc for Top Rated
class TopRatedMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetTopRatedMovies getTopRatedMovies;

  TopRatedMoviesBloc(this.getTopRatedMovies) : super(MoviesInitial()) {
    on<LoadTopRatedMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
  }

  Future<void> _onLoad(LoadTopRatedMovies event, Emitter<MoviesState> emit) async {
    emit(MoviesLoading());
    final result = await getTopRatedMovies(PaginationParams(page: event.page));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) => emit(MoviesLoaded(
        movies: data.movies,
        currentPage: data.page,
        totalPages: data.totalPages,
      )),
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getTopRatedMovies(PaginationParams(page: currentState.currentPage + 1));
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

// Upcoming Movies Bloc
class UpcomingMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetUpcomingMovies getUpcomingMovies;

  UpcomingMoviesBloc(this.getUpcomingMovies) : super(MoviesInitial()) {
    on<LoadUpcomingMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
  }

  Future<void> _onLoad(LoadUpcomingMovies event, Emitter<MoviesState> emit) async {
    emit(MoviesLoading());
    final result = await getUpcomingMovies(PaginationParams(page: event.page));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) => emit(MoviesLoaded(
        movies: data.movies,
        currentPage: data.page,
        totalPages: data.totalPages,
      )),
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getUpcomingMovies(PaginationParams(page: currentState.currentPage + 1));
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

// Now Playing Bloc
class NowPlayingMoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  final GetNowPlayingMovies getNowPlayingMovies;

  NowPlayingMoviesBloc(this.getNowPlayingMovies) : super(MoviesInitial()) {
    on<LoadNowPlayingMovies>(_onLoad);
    on<LoadMoreMovies>(_onLoadMore);
  }

  Future<void> _onLoad(LoadNowPlayingMovies event, Emitter<MoviesState> emit) async {
    emit(MoviesLoading());
    final result = await getNowPlayingMovies(PaginationParams(page: event.page));
    result.fold(
      (failure) => emit(MoviesError(failure.message)),
      (data) => emit(MoviesLoaded(
        movies: data.movies,
        currentPage: data.page,
        totalPages: data.totalPages,
      )),
    );
  }

  Future<void> _onLoadMore(LoadMoreMovies event, Emitter<MoviesState> emit) async {
    if (state is! MoviesLoaded) return;
    final currentState = state as MoviesLoaded;
    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    emit(currentState.copyWith(isLoadingMore: true));
    final result = await getNowPlayingMovies(PaginationParams(page: currentState.currentPage + 1));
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