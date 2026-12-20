import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:haditv/config/theme/app_theme.dart';
import 'package:haditv/core/utils/extension.dart';

class LiveChannelArtwork extends StatelessWidget {
  const LiveChannelArtwork({
    super.key,
    required this.logoUrl,
    required this.size,
    required this.radius,
    this.selected = false,
  });

  final String logoUrl;
  final double size;
  final double radius;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final dark = context.theme.brightness == Brightness.dark;
    final blue = dark ? AppTheme.accentBlueGlow : AppTheme.accentBlueDark;
    final placeholder = Icon(
      Icons.live_tv_rounded,
      size: size * 0.48,
      color: blue,
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(blue.withValues(alpha: 0.10), context.cardBg),
            Color.alphaBlend(blue.withValues(alpha: 0.19), context.cardBg),
          ],
        ),
        border: Border.all(
          color: selected
              ? AppTheme.primaryColor
              : blue.withValues(alpha: 0.18),
        ),
      ),
      child: logoUrl.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: logoUrl,
              fit: BoxFit.cover,
              placeholder: (_, _) => placeholder,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}
