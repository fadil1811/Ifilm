// lib/features/movies/presentation/pages/explore_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/movie_card.dart';
import '../../domain/entities/movie_entity.dart';
import '../bloc/explore_bloc.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final Set<int> _selectedGenreIds = {};

  @override
  void initState() {
    super.initState();
    context.read<ExploreBloc>().add(LoadGenresEvent());
  }

  void _applyFilter() {
    if (_selectedGenreIds.isEmpty) {
      context.read<ExploreBloc>().add(LoadGenresEvent());
    } else {
      context.read<ExploreBloc>().add(
            FilterByGenreEvent(genreIds: _selectedGenreIds.toList()),
          );
    }
  }

  void _resetFilter() {
    setState(() => _selectedGenreIds.clear());
    context.read<ExploreBloc>().add(LoadGenresEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eksplorasi'),
        actions: [
          if (_selectedGenreIds.isNotEmpty)
            TextButton(
              onPressed: _resetFilter,
              child: const Text(
                AppStrings.reset,
                style: TextStyle(color: AppColors.primary),
              ),
            ),
        ],
      ),
      body: BlocBuilder<ExploreBloc, ExploreState>(
        builder: (context, state) {
          if (state is ExploreInitial || state is GenresLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          List<GenreEntity> genres = [];
          List<MovieEntity> movies = [];
          bool isLoadingMovies = false;
          bool isLoadingMore = false;
          bool hasReachedMax = false;
          String? errorMsg;

          if (state is GenresLoaded) {
            genres = state.genres;
          } else if (state is ExploreMoviesLoading) {
            genres = state.genres;
            isLoadingMovies = true;
          } else if (state is ExploreMoviesLoaded) {
            genres = state.genres;
            movies = state.movies;
            isLoadingMore = state.isLoadingMore;
            hasReachedMax = state.hasReachedMax;
          } else if (state is ExploreError) {
            genres = state.genres;
            errorMsg = state.message;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Genre chips
              if (genres.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    AppStrings.filter,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: genres.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final genre = genres[index];
                      final isSelected = _selectedGenreIds.contains(genre.id);
                      return FilterChip(
                        label: Text(genre.name),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedGenreIds.add(genre.id);
                            } else {
                              _selectedGenreIds.remove(genre.id);
                            }
                          });
                          _applyFilter();
                        },
                        selectedColor: AppColors.primary,
                        checkmarkColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : null,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: isSelected ? AppColors.primary : AppColors.darkDivider,
                        ),
                        backgroundColor: AppColors.darkCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1, color: AppColors.darkDivider),
              ],

              // Movie results
              Expanded(
                child: isLoadingMovies
                    ? const MovieGridShimmer()
                    : errorMsg != null
                        ? AppErrorWidget(message: errorMsg!, onRetry: _applyFilter)
                        : movies.isEmpty && _selectedGenreIds.isEmpty
                            ? const EmptyStateWidget(
                                icon: Icons.movie_filter_outlined,
                                title: 'Pilih Genre',
                                description: 'Pilih satu atau lebih genre untuk menemukan film',
                              )
                            : movies.isEmpty
                                ? const EmptyStateWidget(
                                    icon: Icons.search_off_rounded,
                                    title: 'Tidak Ada Film',
                                    description: 'Tidak ada film dengan genre yang dipilih',
                                  )
                                : _ExploreMovieGrid(
                                    movies: movies,
                                    isLoadingMore: isLoadingMore,
                                    hasReachedMax: hasReachedMax,
                                    onLoadMore: () => context.read<ExploreBloc>().add(
                                          LoadMoreExploreEvent(
                                            genreIds: _selectedGenreIds.toList(),
                                          ),
                                        ),
                                  ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExploreMovieGrid extends StatefulWidget {
  final List<MovieEntity> movies;
  final bool isLoadingMore;
  final bool hasReachedMax;
  final VoidCallback onLoadMore;

  const _ExploreMovieGrid({
    required this.movies,
    required this.isLoadingMore,
    required this.hasReachedMax,
    required this.onLoadMore,
  });

  @override
  State<_ExploreMovieGrid> createState() => _ExploreMovieGridState();
}

class _ExploreMovieGridState extends State<_ExploreMovieGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final max = _scrollController.position.maxScrollExtent;
      final pos = _scrollController.offset;
      if (pos >= max * 0.9 && !widget.hasReachedMax && !widget.isLoadingMore) {
        widget.onLoadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.55,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: widget.movies.length + (widget.isLoadingMore ? 2 : 0),
      itemBuilder: (context, index) {
        if (index >= widget.movies.length) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(12),
            ),
          );
        }
        final movie = widget.movies[index];
        return MovieCard(
          movie: movie,
          onTap: () => context.push('/movie/${movie.id}', extra: movie),
        );
      },
    );
  }
}