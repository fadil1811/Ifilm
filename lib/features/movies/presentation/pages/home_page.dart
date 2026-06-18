// lib/features/movies/presentation/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../shared/widgets/movie_card.dart';
import '../bloc/movies_bloc.dart';
import '../../domain/entities/movie_entity.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<String> _tabs = [
    'All',
    AppStrings.popular,
    AppStrings.topRated,
    AppStrings.upcoming,
    AppStrings.nowPlaying,
  ];

  String _selectedCategory = 'All';
  String _selectedYear = 'All';
  late final List<String> _years;

  @override
  void initState() {
    super.initState();
    _years = ['All', ...List.generate(10, (index) => (DateTime.now().year - index).toString())];
    final initialYear = _selectedYear == 'All' ? null : int.parse(_selectedYear);
    context.read<AllMoviesBloc>().add(LoadAllMovies(year: initialYear));
    context.read<PopularMoviesBloc>().add(LoadPopularMovies(year: initialYear));
    context.read<TopRatedMoviesBloc>().add(LoadTopRatedMovies(year: initialYear));
    context.read<UpcomingMoviesBloc>().add(LoadUpcomingMovies(year: initialYear));
    context.read<NowPlayingMoviesBloc>().add(LoadNowPlayingMovies(year: initialYear));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
            title: RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'I',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(
                    text: 'Film',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_rounded),
                onPressed: () => context.push('/settings'),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(kTextTabBarHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        items: _tabs
                            .map((category) => DropdownMenuItem(
                                  value: category,
                                  child: Text(
                                    category,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedCategory = value;
                            });
                          }
                        },
                        dropdownColor: AppColors.darkBackground,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 16),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedYear,
                        items: _years
                            .map((year) => DropdownMenuItem(
                                  value: year,
                                  child: Text(
                                    year,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedYear = value;
                            });
                            final year = value == 'All' ? null : int.parse(value);
                            context.read<AllMoviesBloc>().add(LoadAllMovies(year: year));
                            context.read<PopularMoviesBloc>().add(LoadPopularMovies(year: year));
                            context.read<TopRatedMoviesBloc>().add(LoadTopRatedMovies(year: year));
                            context.read<UpcomingMoviesBloc>().add(LoadUpcomingMovies(year: year));
                            context.read<NowPlayingMoviesBloc>().add(LoadNowPlayingMovies(year: year));
                          }
                        },
                        dropdownColor: AppColors.darkBackground,
                        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: Builder(
          builder: (context) {
            if (_selectedCategory == 'All') return _AllMoviesTab();
            if (_selectedCategory == AppStrings.popular) return _PopularMoviesTab();
            if (_selectedCategory == AppStrings.topRated) return _TopRatedMoviesTab();
            if (_selectedCategory == AppStrings.upcoming) return _UpcomingMoviesTab();
            if (_selectedCategory == AppStrings.nowPlaying) return _NowPlayingMoviesTab();
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

// ===== TAB WIDGETS =====

class _AllMoviesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AllMoviesBloc, MoviesState>(
      builder: (context, state) {
        if (state is MoviesLoading) return const MovieGridShimmer();
        if (state is MoviesError) return AppErrorWidget(message: state.message);
        if (state is MoviesLoaded) {
          if (state.movies.isEmpty) {
            return const EmptyStateWidget(
              title: 'Film tidak ditemukan',
              description: 'Coba pilih kategori atau tahun lain',
            );
          }
          return _MovieGrid(
            movies: state.movies,
            isLoadingMore: state.isLoadingMore,
            hasReachedMax: state.hasReachedMax,
            onLoadMore: () => context.read<AllMoviesBloc>().add(const LoadMoreMovies('all')),
          );
        }
        return const SizedBox();
      },
    );
  }
}

class _PopularMoviesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PopularMoviesBloc, MoviesState>(
      builder: (context, state) {
        if (state is MoviesLoading) return const MovieGridShimmer();
        if (state is MoviesError) {
          return AppErrorWidget(
            message: state.message,
            onRetry: () =>
                context.read<PopularMoviesBloc>().add(const LoadPopularMovies()),
          );
        }
        if (state is MoviesLoaded) {
          return _MovieGrid(
            movies: state.movies,
            isLoadingMore: state.isLoadingMore,
            hasReachedMax: state.hasReachedMax,
            onLoadMore: () => context
                .read<PopularMoviesBloc>()
                .add(const LoadMoreMovies('popular')),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _TopRatedMoviesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TopRatedMoviesBloc, MoviesState>(
      builder: (context, state) {
        if (state is MoviesLoading) return const MovieGridShimmer();
        if (state is MoviesError) {
          return AppErrorWidget(
            message: state.message,
            onRetry: () =>
                context.read<TopRatedMoviesBloc>().add(const LoadTopRatedMovies()),
          );
        }
        if (state is MoviesLoaded) {
          return _MovieGrid(
            movies: state.movies,
            isLoadingMore: state.isLoadingMore,
            hasReachedMax: state.hasReachedMax,
            onLoadMore: () => context
                .read<TopRatedMoviesBloc>()
                .add(const LoadMoreMovies('top_rated')),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _UpcomingMoviesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UpcomingMoviesBloc, MoviesState>(
      builder: (context, state) {
        if (state is MoviesLoading) return const MovieGridShimmer();
        if (state is MoviesError) {
          return AppErrorWidget(
            message: state.message,
            onRetry: () =>
                context.read<UpcomingMoviesBloc>().add(const LoadUpcomingMovies()),
          );
        }
        if (state is MoviesLoaded) {
          return _MovieGrid(
            movies: state.movies,
            isLoadingMore: state.isLoadingMore,
            hasReachedMax: state.hasReachedMax,
            onLoadMore: () => context
                .read<UpcomingMoviesBloc>()
                .add(const LoadMoreMovies('upcoming')),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _NowPlayingMoviesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NowPlayingMoviesBloc, MoviesState>(
      builder: (context, state) {
        if (state is MoviesLoading) return const MovieGridShimmer();
        if (state is MoviesError) {
          return AppErrorWidget(
            message: state.message,
            onRetry: () => context
                .read<NowPlayingMoviesBloc>()
                .add(const LoadNowPlayingMovies()),
          );
        }
        if (state is MoviesLoaded) {
          return _MovieGrid(
            movies: state.movies,
            isLoadingMore: state.isLoadingMore,
            hasReachedMax: state.hasReachedMax,
            onLoadMore: () => context
                .read<NowPlayingMoviesBloc>()
                .add(const LoadMoreMovies('now_playing')),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

// ===== MOVIE GRID WITH INFINITE SCROLL =====

class _MovieGrid extends StatefulWidget {
  final List<MovieEntity> movies;
  final bool isLoadingMore;
  final bool hasReachedMax;
  final VoidCallback onLoadMore;

  const _MovieGrid({
    required this.movies,
    required this.isLoadingMore,
    required this.hasReachedMax,
    required this.onLoadMore,
  });

  @override
  State<_MovieGrid> createState() => _MovieGridState();
}

class _MovieGridState extends State<_MovieGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final max = _scrollController.position.maxScrollExtent;
    final pos = _scrollController.offset;
    if (pos >= max * 0.9 && !widget.hasReachedMax && !widget.isLoadingMore) {
      widget.onLoadMore();
    }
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
          return Shimmer.fromColors(
            baseColor: AppColors.shimmerBase,
            highlightColor: AppColors.shimmerHighlight,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(12),
              ),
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