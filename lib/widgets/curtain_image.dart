import 'package:flutter/material.dart';

import '../core/theme/theme_provider.dart';

ImageProvider<Object> buildCurtainImageProvider({
  required String imageUrl,
  required double devicePixelRatio,
  double? targetWidth,
  double? targetHeight,
}) {
  final cacheWidth =
      targetWidth == null ? null : (targetWidth * devicePixelRatio).round();
  final cacheHeight =
      targetHeight == null ? null : (targetHeight * devicePixelRatio).round();

  return ResizeImage.resizeIfNeeded(
    cacheWidth,
    cacheHeight,
    NetworkImage(imageUrl),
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
  }) : assert(imageUrl != null || imageProvider != null);

  @override
  Widget build(BuildContext context) {
    final colors = ThemeProvider.of(context).colors;
    final provider = imageProvider ??
        buildCurtainImageProvider(
          imageUrl: imageUrl!,
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          targetWidth: targetWidth,
          targetHeight: targetHeight,
        );

    return Image(
      image: provider,
      fit: fit,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) {
          return child;
        }

        return Container(
          color: colors.cardBg,
          alignment: Alignment.center,
          child: Icon(
            Icons.image,
            size: iconSize,
            color: colors.textSecondary.withValues(alpha: 0.3),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        color: colors.cardBg,
        alignment: Alignment.center,
        child: Icon(
          Icons.image,
          size: iconSize,
          color: colors.textSecondary.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}
