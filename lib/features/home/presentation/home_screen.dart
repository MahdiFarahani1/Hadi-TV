import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:haditv/config/theme/app_theme.dart';
import 'package:haditv/core/di/injection.dart';
import 'package:haditv/core/widgets/error_widget.dart';
import 'package:haditv/core/widgets/header.dart';
import 'package:haditv/features/articles/domain/entities/article.dart';
import 'package:haditv/features/live_tv/domain/entities/live_channel.dart';
import 'package:haditv/features/videos/domain/entities/video.dart';
import 'package:haditv/features/home/domain/usecases/get_home_content_usecase.dart';
import 'package:haditv/core/widgets/article_card.dart';
import 'package:haditv/core/widgets/empty_widget.dart';
import 'package:haditv/core/widgets/skeleton.dart';
import 'package:haditv/core/widgets/video_card.dart';
import 'package:haditv/core/utils/extension.dart';
import 'package:haditv/features/live_tv/domain/usecases/get_live_channels_usecase.dart';
import 'package:haditv/features/live_tv/presentation/cubit/live_tv_cubit.dart';
import 'package:haditv/features/live_tv/presentation/cubit/live_tv_state.dart';
import 'package:haditv/features/live_tv/presentation/widgets/live_channel_artwork.dart';
import 'cubit/home_cubit.dart';
import 'cubit/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              HomeCubit(getHomeContentUseCase: getIt<GetHomeContentUseCase>())
                ..loadHomeData(),
        ),
        BlocProvider(
          create: (_) =>
              LiveTvCubit(getIt<GetLiveChannelsUseCase>())..loadChannels(),
        ),
      ],
      child: const Scaffold(body: HomeView()),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HomeView
// ─────────────────────────────────────────────────────────────────────────────

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () => Future.wait([
            context.read<HomeCubit>().loadHomeData(),
            context.read<LiveTvCubit>().loadChannels(),
          ]),
          color: AppTheme.primaryColor,
          backgroundColor: context.cardBg,
          displacement: 60,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              const MainHeader(pageName: 'Home'),
              BlocBuilder<LiveTvCubit, LiveTvState>(
                builder: (context, live) => SliverToBoxAdapter(
                  child: switch (live) {
                    LiveTvLoaded(:final channels) => _buildLiveChannelsSection(
                      context,
                      channels,
                    ),
                    LiveTvLoading() => SizedBox(
                      height: 132,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: 5,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (_, _) => const SizedBox(
                          width: 96,
                          child: Center(
                            child: Skeleton(
                              width: 58,
                              height: 58,
                              borderRadius: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    LiveTvError() => TextButton.icon(
                      onPressed: () =>
                          context.read<LiveTvCubit>().loadChannels(),
                      icon: const Icon(Icons.refresh),
                      label: Text(
                        '${context.tr('live_channels')} · ${context.tr('retry')}',
                      ),
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
              ),
              if (state is HomeLoading)
                const SliverToBoxAdapter(child: HomeSkeletonBody())
              else if (state is HomeError)
                SliverFillRemaining(
                  child: CustomErrorWidget(
                    message: state.message,
                    onRetry: () => context.read<HomeCubit>().loadHomeData(),
                  ),
                )
              else if (state is HomeLoaded)
                _buildLoadedBody(context, state),
            ],
          ),
        );
      },
    );
  }

  // ─── Loaded State ──────────────────────────────────────────────────────────

  Widget _buildLoadedBody(BuildContext context, HomeLoaded state) {
    final content = state.content;
    final hasLatestVideos = content.latestVideos.isNotEmpty;
    final hasLatestArticles = content.latestArticles.isNotEmpty;

    if (!hasLatestVideos && !hasLatestArticles) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: AppEmptyWidget(
          icon: Icons.grid_off_rounded,
          title: context.tr('no_content_found'),
          subtitle: context.tr('no_content_subtitle'),
          actionLabel: context.tr('retry'),
          onAction: () => context.read<HomeCubit>().loadHomeData(),
        ),
      );
    }

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasLatestVideos)
            _buildSection(
              context,
              title: context.tr('latest_videos'),
              onSeeAll: () => context.go('/videos'),
              child: _buildVideoRow(context, content.latestVideos),
            ),

          // Latest Articles
          if (hasLatestArticles)
            _buildSection(
              context,
              title: context.tr('latest_articles'),
              onSeeAll: () => context.go('/articles'),
              child: _buildArticleRow(context, content.latestArticles),
            ),

          const SizedBox(height: 110),
        ],
      ),
    );
  }

  // ─── Live Channels ─────────────────────────────────────────────────────────

  Widget _buildLiveChannelsSection(
    BuildContext context,
    List<LiveChannel> channels,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 16, 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.liveRedColor,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.liveRedColor.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, color: Colors.white, size: 7),
                    const SizedBox(width: 5),
                    Text(
                      'LIVE',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                context.tr('live_channels'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 132 + (MediaQuery.textScalerOf(context).scale(14) - 14) * 3,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: channels.length,
            itemBuilder: (context, index) {
              return _LiveChannelChip(channel: channels[index]);
            },
          ),
        ),
        const SizedBox(height: 10),
        Divider(
          color: context.theme.dividerColor,
          height: 1,
          indent: 20,
          endIndent: 20,
        ),
      ],
    );
  }

  // ─── Section Builder ───────────────────────────────────────────────────────

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required VoidCallback onSeeAll,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 12, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 1.5,
                    height: 17.5,
                    decoration: BoxDecoration(
                      color: context.accentBlue,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  context.gap(6),
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        context.tr('see_all'),
                        style: GoogleFonts.plusJakartaSans(
                          color: AppTheme.primaryColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.primaryColor,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        child,
        const SizedBox(height: 4),
      ],
    );
  }

  // ─── Video Row ─────────────────────────────────────────────────────────────

  Widget _buildVideoRow(BuildContext context, List<Video> videos) {
    return SizedBox(
      height: 198,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: videos.length,
        itemBuilder: (context, index) {
          final video = videos[index];
          return VideoCard(
            video: video,
            onTap: () =>
                context.push('/videos/detail/${video.id}', extra: video),
          );
        },
      ),
    );
  }

  // ─── Article Row ───────────────────────────────────────────────────────────

  Widget _buildArticleRow(BuildContext context, List<Article> articles) {
    return SizedBox(
      height: 116,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: articles.length,
        itemBuilder: (context, index) {
          final article = articles[index];
          return ArticleCard(
            article: article,
            onTap: () =>
                context.push('/articles/detail/${article.id}', extra: article),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Live Channel Chip
// ─────────────────────────────────────────────────────────────────────────────

class _LiveChannelChip extends StatelessWidget {
  final LiveChannel channel;

  const _LiveChannelChip({required this.channel});

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(16));
    final dark = context.theme.brightness == Brightness.dark;
    final blue = dark ? AppTheme.accentBlueGlow : AppTheme.accentBlueDark;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: SizedBox(
        width: 96,
        child: Material(
          color: context.cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: blue.withValues(alpha: 0.18)),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: () => context.go('/live', extra: channel),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.circle,
                          size: 5,
                          color: AppTheme.accentBlueDark,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            context.tr('live_badge'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textDark,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 5),
                  LiveChannelArtwork(
                    logoUrl: channel.logoUrl,
                    size: 52,
                    radius: 16,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    channel.label.isNotEmpty
                        ? channel.label
                        : channel.channelName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (channel.label.isNotEmpty)
                    Text(
                      channel.channelName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.theme.textTheme.labelSmall?.copyWith(
                        color: context.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Skeleton / Loading View
// ─────────────────────────────────────────────────────────────────────────────

class HomeSkeletonBody extends StatelessWidget {
  const HomeSkeletonBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Banner Skeleton
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Skeleton(
            width: double.infinity,
            height: 224,
            borderRadius: 24,
          ),
        ),
        const SizedBox(height: 20),

        // Section 1
        _skeletonSection(context),
        const SizedBox(height: 24),

        // Section 2
        _skeletonSection(context),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _skeletonSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Skeleton(width: 140, height: 14, borderRadius: 6),
              Skeleton(width: 60, height: 26, borderRadius: 10),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 195,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: 3,
            itemBuilder: (_, __) => const VideoCardSkeleton(),
          ),
        ),
      ],
    );
  }
}
