import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/theme_provider.dart';
import 'common/shimmer_placeholder.dart';

ImageProvider<Object>? buildCurtainImageProvider({
  required String? imageUrl,
  required double devicePixelRatio,
  double? targetWidth,
  double? targetHeight,
}) {
  final normalizedImageUrl = imageUrl?.trim() ?? '';
  if (normalizedImageUrl.isEmpty) return null;

  final cacheWidth =
      targetWidth == null ? null : (targetWidth * devicePixelRatio).round();
  final cacheHeight =
      targetHeight == null ? null : (targetHeight * devicePixelRatio).round();

  return ResizeImage.resizeIfNeeded(
    cacheWidth,
    cacheHeight,
    NetworkImage(normalizedImageUrl),
  );
}

class CurtainImage extends StatelessWidget {
  final String? imageUrl;
  final ImageProvider<Object>? imageProvider;
  final BoxFit fit;
  final double? targetWidth;
  final double? targetHeight;
  final double iconSize;

  const CurtainImage({
    super.key,
    this.imageUrl,
    this.imageProvider,
    this.fit = BoxFit.cover,
    this.targetWidth,
    this.targetHeight,
    this.iconSize = 50,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeProvider.of(context).colors;
    final provider = imageProvider ??
        buildCurtainImageProvider(
          imageUrl: imageUrl,
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          targetWidth: targetWidth,
          targetHeight: targetHeight,
        );

    if (provider == null) {
      return _buildFallbackSurface(
        colors,
        icon: Icons.hide_image_rounded,
      );
    }

    return Image(
      image: provider,
      fit: fit,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (currentChild, previousChildren) => Stack(
            fit: StackFit.expand,
            children: [
              ...previousChildren,
              if (currentChild != null) currentChild,
            ],
          ),
          child: wasSynchronouslyLoaded || frame != null
              ? KeyedSubtree(
                  key: const ValueKey('curtain-image-loaded'),
                  child: child,
                )
              : KeyedSubtree(
                  key: const ValueKey('curtain-image-loading'),
                  child: _buildLoadingPlaceholder(colors),
                ),
        );
      },
      errorBuilder: (_, __, ___) => _buildFallbackSurface(
        colors,
        icon: Icons.broken_image_rounded,
      ),
    );
  }

  Widget _buildLoadingPlaceholder(AppColorScheme colors) {
    final baseColor = Color.alphaBlend(
      colors.primary.withValues(
        alpha: colors.brightness == Brightness.light ? 0.04 : 0.08,
      ),
      colors.cardBg,
    );
    final highlightColor = Color.alphaBlend(
      colors.secondary.withValues(
        alpha: colors.brightness == Brightness.light ? 0.14 : 0.2,
      ),
      colors.surface,
    );

    return ShimmerPlaceholder(
      baseColor: baseColor,
      highlightColor: highlightColor,
    );
  }

  Widget _buildFallbackSurface(
    AppColorScheme colors, {
    required IconData icon,
  }) {
    return Container(
      color: colors.cardBg,
      alignment: Alignment.center,
      child: Icon(
        icon,
        size: iconSize,
        color: colors.textSecondary.withValues(alpha: 0.32),
      ),
    );
  }
}
