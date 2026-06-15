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

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _tabs = [
    AppStrings.popular,
    AppStrings.topRated,
    AppStrings.upcoming,
    AppStrings.nowPlaying,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    context.read<PopularMoviesBloc>().add(const LoadPopularMovies());
    context.read<TopRatedMoviesBloc>().add(const LoadTopRatedMovies());
    context.read<UpcomingMoviesBloc>().add(const LoadUpcomingMovies());
    context.read<NowPlayingMoviesBloc>().add(const LoadNowPlayingMovies());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: _tabs.map((t) => Tab(text: t)).toList(),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _PopularMoviesTab(),
            _TopRatedMoviesTab(),
            _UpcomingMoviesTab(),
            _NowPlayingMoviesTab(),
          ],
        ),
      ),
    );
  }
}

// ===== TAB WIDGETS =====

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