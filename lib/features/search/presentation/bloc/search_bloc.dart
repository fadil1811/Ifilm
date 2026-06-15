// lib/features/search/presentation/bloc/search_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../movies/domain/entities/movie_entity.dart';
import '../../../movies/domain/usecases/movie_usecases.dart';
import '../../../../core/utils/usecase.dart';

// ===== EVENTS =====
abstract class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

class SearchMoviesEvent extends SearchEvent {
  final String query;
  const SearchMoviesEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class ClearSearch extends SearchEvent {}

// ===== STATES =====
abstract class SearchState extends Equatable {
  const SearchState();
  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {}
class SearchLoading extends SearchState {}

class SearchLoaded extends SearchState {
  final List<MovieEntity> movies;
  const SearchLoaded(this.movies);
  @override
  List<Object?> get props => [movies];
}

class SearchError extends SearchState {
  final String message;
  const SearchError(this.message);
  @override
  List<Object?> get props => [message];
}

// ===== BLOC =====
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchMovies searchMovies;

  SearchBloc(this.searchMovies) : super(SearchInitial()) {
    on<SearchMoviesEvent>(_onSearchMovies);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onSearchMovies(
    SearchMoviesEvent event,
    Emitter<SearchState> emit,
  ) async {
    if (event.query.isEmpty) {
      emit(SearchInitial());
      return;
    }
    emit(SearchLoading());
    final result = await searchMovies(SearchParams(query: event.query));
    result.fold(
      (failure) => emit(SearchError(failure.message)),
      (data) => emit(SearchLoaded(data.movies)),
    );
  }

  void _onClearSearch(ClearSearch event, Emitter<SearchState> emit) {
    emit(SearchInitial());
  }
}
