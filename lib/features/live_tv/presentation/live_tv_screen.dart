import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:haditv/config/theme/app_theme.dart';
import 'package:haditv/core/di/injection.dart';
import 'package:haditv/core/widgets/error_widget.dart';
import 'package:haditv/core/widgets/header.dart';
import 'package:haditv/features/live_tv/domain/entities/live_channel.dart';
import 'package:haditv/features/live_tv/domain/usecases/get_live_channels_usecase.dart';
import 'package:haditv/features/live_tv/presentation/widgets/live_tv_skeleton.dart';
import 'package:haditv/features/live_tv/presentation/widgets/android_live_player.dart';
import 'package:haditv/features/live_tv/presentation/widgets/live_channel_artwork.dart';
import 'package:haditv/features/videos/presentation/widgets/video_player_widget.dart';
import 'package:haditv/core/utils/extension.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';
import 'cubit/live_tv_cubit.dart';
import 'cubit/live_tv_state.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Screen entry point
// ─────────────────────────────────────────────────────────────────────────────

class LiveTvScreen extends StatelessWidget {
  final LiveChannel? initialChannel;

  const LiveTvScreen({super.key, this.initialChannel});

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      key: ValueKey((language, initialChannel?.selectionKey)),
      create: (_) =>
          LiveTvCubit(getIt<GetLiveChannelsUseCase>(), languageCode: language)
            ..loadChannels(initialChannel: initialChannel),
      child: const Scaffold(body: LiveTvView()),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Root view – handles loading / error / loaded states
// ─────────────────────────────────────────────────────────────────────────────

class LiveTvView extends StatelessWidget {
  const LiveTvView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LiveTvCubit, LiveTvState>(
      builder: (context, state) {
        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            const MainHeader(pageName: 'Live TV', showVolumeSlider: true),
            if (state is LiveTvLoading)
              const SliverToBoxAdapter(child: LiveTvSkeleton())
            else if (state is LiveTvError)
              SliverFillRemaining(
                child: CustomErrorWidget(
                  message: state.message,
                  onRetry: () => context.read<LiveTvCubit>().loadChannels(),
                ),
              )
            else if (state is LiveTvLoaded)
              _LiveTvContent(state: state),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Main content – player + info card + channel list
// ─────────────────────────────────────────────────────────────────────────────

class _LiveTvContent extends StatelessWidget {
  final LiveTvLoaded state;
  const _LiveTvContent({required this.state});

  @override
  Widget build(BuildContext context) {
    final selected = state.selectedChannel;
    final liveChannels = state.channels.where((c) => c.isLive).toList();

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selected.isLive)
              _buildPlayer(context)
            else
              _OfflinePlayerPlaceholder(channelName: selected.channelName),
            if (selected.streamUrls.length > 1)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () => _showUrlPickerSheet(context, state),
                  icon: const Icon(Icons.settings_input_antenna),
                  label: Text(context.tr('switch_server')),
                ),
              ),
            const SizedBox(height: 12),
            if (liveChannels.isNotEmpty)
              _LiveChannelsBanner(
                liveChannels: liveChannels,
                selectedChannel: selected,
                onSelectChannel: (channel) => _onChannelTap(context, channel),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer(BuildContext context) {
    final VoidCallback? fallback =
        state.selectedUrlIndex + 1 < state.selectedChannel.streamUrls.length
        ? () {
            final cubit = context.read<LiveTvCubit>();
            if (identical(cubit.state, state)) {
              cubit.selectUrl(state.selectedUrlIndex + 1);
            }
          }
        : null;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return AndroidLivePlayer(
        url: state.activeStreamUrl,
        onPlaybackError: fallback,
      );
    }
    return VideoPlayerWidget(
      videoUrl: state.activeStreamUrl,
      isLive: true,
      onPlaybackError: fallback,
    );
  }

  /// Tapping a channel: if already selected show URL picker, otherwise switch.
  void _onChannelTap(BuildContext context, LiveChannel ch) {
    final cubit = context.read<LiveTvCubit>();
    final current = state;

    if (ch.selectionKey == current.selectedChannel.selectionKey) {
      // Same channel – show URL picker
      if (ch.streamUrls.length > 1) {
        _showUrlPickerSheet(context, current);
      }
    } else {
      cubit.selectChannel(ch);
    }
  }

  void _showUrlPickerSheet(BuildContext context, LiveTvLoaded loaded) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<LiveTvCubit>(),
        child: _UrlPickerSheet(state: loaded),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Offline placeholder shown instead of the video player
// ─────────────────────────────────────────────────────────────────────────────

class _OfflinePlayerPlaceholder extends StatelessWidget {
  final String channelName;
  const _OfflinePlayerPlaceholder({required this.channelName});

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0),
      height: 210,
      color: isDark ? AppTheme.darkCard : AppTheme.lightBg,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.darkSurface : AppTheme.lightSurface),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.tv_off_rounded,
                size: 40,
                color: isDark ? AppTheme.textMuted : AppTheme.textDarkMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              channelName,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isDark ? AppTheme.textMuted : AppTheme.textDarkMuted,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('off_air_subtitle'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: isDark
                    ? AppTheme.textMuted.withOpacity(0.6)
                    : AppTheme.textDarkMuted.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Now-playing info card
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// URL Picker Bottom Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _UrlPickerSheet extends StatelessWidget {
  final LiveTvLoaded state;
  const _UrlPickerSheet({required this.state});

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;
    final channel = state.selectedChannel;
    final urls = channel.streamUrls;

    return BlocBuilder<LiveTvCubit, LiveTvState>(
      builder: (context, cubitState) {
        final activeIndex = cubitState is LiveTvLoaded
            ? cubitState.selectedUrlIndex
            : state.selectedUrlIndex;

        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.darkCard : AppTheme.lightCard)
                    .withOpacity(0.95),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: Border(
                  top: BorderSide(
                    color: (isDark
                        ? AppTheme.darkBorder
                        : AppTheme.lightBorder),
                    width: 1,
                  ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkBorder
                            : AppTheme.lightBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.stream_rounded,
                            color: AppTheme.primaryColor,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                channel.channelName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                              Text(
                                context.tr('select_server_quality'),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: context.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _LiveBadge(),
                      ],
                    ),
                  ),

                  const Divider(height: 1),
                  const SizedBox(height: 8),

                  // URL list
                  ...urls.asMap().entries.map((entry) {
                    final index = entry.key;
                    final url = entry.value;
                    final isActive = index == activeIndex;

                    return _UrlOptionTile(
                          index: index,
                          url: url,
                          isActive: isActive,
                          isDark: isDark,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            context.read<LiveTvCubit>().selectUrl(index);
                            Navigator.of(context).pop();
                          },
                        )
                        .animate(delay: (index * 60).ms)
                        .fadeIn(duration: 200.ms)
                        .slideY(begin: 0.08, end: 0, duration: 200.ms);
                  }),

                  const SizedBox(height: 16),
                  const SafeArea(child: SizedBox(height: 8)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Single URL option row inside the bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _UrlOptionTile extends StatefulWidget {
  final int index;
  final String url;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _UrlOptionTile({
    required this.index,
    required this.url,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_UrlOptionTile> createState() => _UrlOptionTileState();
}

class _UrlOptionTileState extends State<_UrlOptionTile> {
  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isActive
        ? AppTheme.primaryColor.withOpacity(0.08)
        : Colors.transparent;
    final borderColor = widget.isActive
        ? AppTheme.primaryColor.withOpacity(0.3)
        : (widget.isDark ? AppTheme.darkBorder : AppTheme.lightBorder);

    return ZoomTapAnimation(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            // Index number circle
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: widget.isActive
                    ? AppTheme.primaryColor
                    : (widget.isDark
                          ? AppTheme.darkSurface
                          : AppTheme.lightSurface),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  '${widget.index + 1}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: widget.isActive
                        ? Colors.black
                        : context.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // URL label
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${context.tr('server')} ${widget.index + 1}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: widget.isActive
                          ? AppTheme.primaryColor
                          : context.textPrimary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Active indicator
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: widget.isActive
                  ? Container(
                      key: const ValueKey('active'),
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.black,
                        size: 14,
                      ),
                    )
                  : Icon(
                      key: const ValueKey('idle'),
                      Icons.play_circle_outline_rounded,
                      color: context.textSecondary.withOpacity(0.5),
                      size: 22,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveBadge extends StatefulWidget {
  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: AppTheme.liveRedColor.withOpacity(0.9),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: 0.5 + _ctrl.value * 0.5,
              child: const Icon(Icons.circle, color: Colors.white, size: 6),
            ),
            const SizedBox(width: 4),
            Text(
              context.tr('on_air'),
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Banner displaying all currently live channels horizontally
// ─────────────────────────────────────────────────────────────────────────────

class _LiveChannelsBanner extends StatelessWidget {
  const _LiveChannelsBanner({
    required this.liveChannels,
    required this.selectedChannel,
    required this.onSelectChannel,
  });

  final List<LiveChannel> liveChannels;
  final LiveChannel selectedChannel;
  final ValueChanged<LiveChannel> onSelectChannel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(
                Icons.sensors_rounded,
                size: 18,
                color: AppTheme.accentBlueLight,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('live_broadcasting'),
                  style: context.theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: liveChannels.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final channel = liveChannels[index];
              return _LiveChannelCard(
                channel: channel,
                isSelected:
                    channel.selectionKey == selectedChannel.selectionKey,
                onTap: () => onSelectChannel(channel),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LiveChannelCard extends StatelessWidget {
  const _LiveChannelCard({
    required this.channel,
    required this.isSelected,
    required this.onTap,
  });

  final LiveChannel channel;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.theme.brightness == Brightness.dark;
    final blue = dark ? AppTheme.accentBlueGlow : AppTheme.accentBlueDark;
    const radius = BorderRadius.all(Radius.circular(16));

    return SizedBox(
      width: 148,
      child: Semantics(
        selected: isSelected,
        button: true,
        child: Material(
          color: isSelected
              ? Color.alphaBlend(blue.withValues(alpha: 0.12), context.cardBg)
              : context.cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: isSelected
                  ? blue.withValues(alpha: 0.65)
                  : blue.withValues(alpha: 0.18),
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  LiveChannelArtwork(
                    logoUrl: channel.logoUrl,
                    size: 36,
                    radius: 10,
                    selected: isSelected,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          channel.channelName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.theme.textTheme.labelLarge?.copyWith(
                            color: isSelected ? blue : context.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (channel.label.isNotEmpty)
                          Text(
                            channel.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.theme.textTheme.labelSmall?.copyWith(
                              color: context.textSecondary,
                            ),
                          ),
                      ],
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
