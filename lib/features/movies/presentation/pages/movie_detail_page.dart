// lib/features/movies/presentation/pages/movie_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/widgets/movie_card.dart';
import '../../domain/entities/movie_entity.dart';
import '../bloc/movie_detail_bloc.dart';
import '../../../favorite/presentation/bloc/favorite_bloc.dart';

class MovieDetailPage extends StatefulWidget {
  final int movieId;
  final MovieEntity? moviePreview;

  const MovieDetailPage({
    super.key,
    required this.movieId,
    this.moviePreview,
  });

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  YoutubePlayerController? _ytController;
  bool _showPlayer = false;

  @override
  void initState() {
    super.initState();
    context.read<MovieDetailBloc>().add(LoadMovieDetail(widget.movieId));
    if (context.read<FavoriteBloc>().state is! FavoriteLoaded) {
      context.read<FavoriteBloc>().add(LoadFavoritesEvent());
    }
  }

  @override
  void dispose() {
    _ytController?.close();
    super.dispose();
  }

  void _playTrailer(String key) {
    setState(() {
      _ytController = YoutubePlayerController.fromVideoId(
        videoId: key,
        autoPlay: true,
        params: const YoutubePlayerParams(
          mute: false,
          showFullscreenButton: true,
        ),
      );
      _showPlayer = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MovieDetailBloc, MovieDetailState>(
        builder: (context, state) {
          if (state is MovieDetailLoading) {
            return _buildLoadingState();
          }
          if (state is MovieDetailError) {
            return Scaffold(
              appBar: AppBar(),
              body: AppErrorWidget(
                message: state.message,
                onRetry: () =>
                    context.read<MovieDetailBloc>().add(LoadMovieDetail(widget.movieId)),
              ),
            );
          }
          if (state is MovieDetailLoaded) {
            return _buildDetail(state.movie);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(expandedHeight: 280, pinned: true),
        SliverToBoxAdapter(
          child: Shimmer.fromColors(
            baseColor: AppColors.shimmerBase,
            highlightColor: AppColors.shimmerHighlight,
            child: Column(
              children: List.generate(
                5,
                (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  height: 20,
                  decoration: BoxDecoration(
                    color: AppColors.shimmerBase,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetail(MovieDetailEntity movie) {
    final trailers = movie.videos.where((v) => v.isYouTubeTrailer).toList();

    return CustomScrollView(
      slivers: [
        // === APP BAR WITH BACKDROP ===
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          stretch: true,
          backgroundColor: AppColors.darkBackground,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => context.pop(),
            ),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(12),
              ),
              child: BlocBuilder<FavoriteBloc, FavoriteState>(
                builder: (context, favState) {
                  bool isFav = false;
                  if (favState is FavoriteLoaded) {
                    isFav = favState.favorites.any((m) => m.id == movie.id);
                  }
                  return IconButton(
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        key: ValueKey(isFav),
                        color: isFav ? AppColors.primary : Colors.white,
                      ),
                    ),
                    onPressed: () {
                      if (isFav) {
                        context.read<FavoriteBloc>().add(RemoveFromFavoritesEvent(movie.id));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(AppStrings.dihapusDariFavorit),
                            behavior: SnackBarBehavior.floating,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      } else {
                        final movieEntity = widget.moviePreview ?? MovieEntity(
                          id: movie.id,
                          title: movie.title,
                          overview: movie.overview,
                          posterPath: movie.posterPath,
                          backdropPath: movie.backdropPath,
                          voteAverage: movie.voteAverage,
                          voteCount: movie.voteCount,
                          releaseDate: movie.releaseDate,
                          genreIds: movie.genres.map((g) => g.id).toList(),
                          originalLanguage: movie.originalLanguage,
                          adult: false,
                          popularity: 0.0,
                        );
                        context.read<FavoriteBloc>().add(AddToFavoritesEvent(movieEntity));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(AppStrings.ditambahkanKeFavorit),
                            behavior: SnackBarBehavior.floating,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Backdrop
                movie.backdropPath != null
                    ? CachedNetworkImage(
                        imageUrl: ApiConstants.backdropUrl(movie.backdropPath),
                        fit: BoxFit.cover,
                      )
                    : Container(color: AppColors.darkCard),
                // Gradient overlay
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, AppColors.darkBackground],
                    ),
                  ),
                ),
                // Poster + Info overlay at bottom
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Poster
                      Hero(
                        tag: 'movie_poster_${movie.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: ApiConstants.posterUrl(movie.posterPath),
                            width: 90,
                            height: 135,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (movie.tagline != null && movie.tagline!.isNotEmpty)
                              Text(
                                movie.tagline!,
                                style: const TextStyle(
                                  color: AppColors.textSecondaryDark,
                                  fontSize: 12,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, color: AppColors.gold, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${AppHelpers.formatRating(movie.voteAverage)} (${AppHelpers.formatVoteCount(movie.voteCount)})',
                                  style: const TextStyle(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // === QUICK INFO ===
                _QuickInfoRow(movie: movie),
                const SizedBox(height: 20),

                // === TRAILER BUTTON ===
                if (_showPlayer && _ytController != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: YoutubePlayer(
                      controller: _ytController!,
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: trailers.isNotEmpty ? () => _playTrailer(trailers.first.key) : null,
                      icon: Icon(trailers.isNotEmpty ? Icons.play_circle_fill_rounded : Icons.videocam_off_rounded),
                      label: Text(
                        trailers.isNotEmpty ? 'Tonton Trailer' : 'Trailer Tidak Tersedia', 
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: trailers.isNotEmpty ? AppColors.primary : Colors.grey.withValues(alpha: 0.2),
                        foregroundColor: trailers.isNotEmpty ? Colors.white : Colors.white54,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),

                // === GENRES ===
                if (movie.genres.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: movie.genres
                        .map((g) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
                              ),
                              child: Text(
                                g.name,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                ],

                // === SYNOPSIS ===
                const _SectionTitle(title: AppStrings.sinopsis),
                const SizedBox(height: 8),
                _ExpandableText(
                  text: (movie.overview == null || movie.overview!.trim().isEmpty) 
                      ? 'Tidak ada sinopsis tersedia.' 
                      : movie.overview!
                ),
                const SizedBox(height: 20),

                // === CAST ===
                if (movie.cast.isNotEmpty) ...[
                  const _SectionTitle(title: AppStrings.pemain),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 130,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: movie.cast.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final cast = movie.cast[index];
                        return SizedBox(
                          width: 80,
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(40),
                                child: cast.profilePath != null
                                    ? CachedNetworkImage(
                                        imageUrl: ApiConstants.profileUrl(cast.profilePath!),
                                        width: 70,
                                        height: 70,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 70,
                                        height: 70,
                                        color: AppColors.darkCard,
                                        child: const Icon(Icons.person_rounded,
                                            color: AppColors.textSecondaryDark),
                                      ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                cast.name,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                              if (cast.character != null)
                                Text(
                                  cast.character!,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: AppColors.textSecondaryDark,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // === CREW ===
                if (movie.crew.isNotEmpty) ...[
                  const _SectionTitle(title: 'Kru & Tim Produksi'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 130,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: movie.crew.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final crew = movie.crew[index];
                        return SizedBox(
                          width: 80,
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(40),
                                child: crew.profilePath != null
                                    ? CachedNetworkImage(
                                        imageUrl: ApiConstants.profileUrl(crew.profilePath!),
                                        width: 70,
                                        height: 70,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 70,
                                        height: 70,
                                        color: AppColors.darkCard,
                                        child: const Icon(Icons.person_rounded,
                                            color: AppColors.textSecondaryDark),
                                      ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                crew.name,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                              if (crew.job != null)
                                Text(
                                  crew.job!,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: AppColors.textSecondaryDark,
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // === RECOMMENDATIONS ===
                if (movie.recommendations.isNotEmpty) ...[
                  const _SectionTitle(title: AppStrings.rekomendasiFilm),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: movie.recommendations.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final rec = movie.recommendations[index];
                        return SizedBox(
                          width: 120,
                          child: MovieCard(
                            movie: rec,
                            onTap: () => context.push('/movie/${rec.id}', extra: rec),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // === REVIEWS ===
                if (movie.reviews.isNotEmpty) ...[
                  const _SectionTitle(title: AppStrings.ulasan),
                  const SizedBox(height: 12),
                  ...movie.reviews.take(5).map((review) => _ReviewCard(review: review)),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickInfoRow extends StatelessWidget {
  final MovieDetailEntity movie;
  const _QuickInfoRow({required this.movie});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _InfoChip(
          icon: Icons.calendar_today_rounded,
          label: AppHelpers.getYear(movie.releaseDate),
        ),
        _InfoChip(
          icon: Icons.timer_rounded,
          label: AppHelpers.formatRuntime(movie.runtime),
        ),
        _InfoChip(
          icon: Icons.language_rounded,
          label: AppHelpers.languageName(movie.originalLanguage),
        ),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.info_outline, size: 14, color: AppColors.textSecondaryDark),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 20,
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _ExpandableText extends StatefulWidget {
  final String text;
  const _ExpandableText({required this.text});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          maxLines: _expanded ? null : 4,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7),
        ),
        if (widget.text.length > 200)
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Text(
              _expanded ? 'Tampilkan lebih sedikit' : 'Baca selengkapnya',
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewEntity review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primary.withValues(alpha: 0.3),
                backgroundImage: review.avatarPath != null
                    ? NetworkImage(ApiConstants.profileUrl(review.avatarPath))
                    : null,
                child: review.avatarPath == null
                    ? Text(
                        review.author.isNotEmpty ? review.author[0].toUpperCase() : '?',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.author, style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (review.rating != null)
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: AppColors.gold, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            review.rating!.toStringAsFixed(1),
                            style: const TextStyle(color: AppColors.gold, fontSize: 12),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            review.content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 13, height: 1.6),
          ),
        ],
      ),
    );
  }
}