import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'fullscreen_image_screen.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/app_localizations.dart';
import '../../services/supabase_service.dart';
import '../../widgets/curtain_image.dart';

// Detail Screen
class DetailScreen extends StatelessWidget {
  final CurtainStyle style;
  final String languageCode;
  final Function(CurtainStyle? style)? onSwitchToCalculator;

  const DetailScreen(
      {Key? key,
      required this.style,
      required this.languageCode,
      this.onSwitchToCalculator})
      : super(key: key);

  String get _imageHeroTag => 'curtain_detail_${style.id}';

  Future<void> _openFullscreenImage(
    BuildContext context,
    ImageProvider<Object> imageProvider,
  ) async {
    await precacheImage(imageProvider, context);
    if (!context.mounted) return;

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (_, __, ___) => FullscreenImageScreen(
          imageProvider: imageProvider,
          heroTag: _imageHeroTag,
        ),
        transitionDuration: const Duration(milliseconds: 220),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOut,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(languageCode);
    final colors = ThemeProvider.of(context).colors;
    final previewImageProvider = buildCurtainImageProvider(
      imageUrl: style.imageUrl,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );

    return Scaffold(
      backgroundColor: colors.background,
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).padding.bottom > 0
                ? MediaQuery.of(context).padding.bottom
                : 20),
        decoration: BoxDecoration(
          color: colors.background,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              final onSwitch = onSwitchToCalculator;
              Navigator.pop(context);
              onSwitch?.call(style);
            },
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colors.secondary,
                    colors.secondary.withValues(alpha: 0.85)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                      color: colors.secondary.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6))
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calculate_rounded,
                      color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    loc.t('calculate'),
                    style: GoogleFonts.inter(
                        fontSize: 17,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 400,
            pinned: true,
            backgroundColor: colors.background,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: colors.primary.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: previewImageProvider == null
                          ? null
                          : () => _openFullscreenImage(
                                context,
                                previewImageProvider,
                              ),
                      child: Hero(
                        tag: _imageHeroTag,
                        child: CurtainImage(
                          imageUrl: style.imageUrl,
                          imageProvider: previewImageProvider,
                          iconSize: 80,
                        ),
                      ),
                    ),
                  ),
                  if (previewImageProvider != null)
                    Positioned(
                      right: 18,
                      bottom: 42,
                      child: Material(
                        color: Colors.black.withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          onTap: () => _openFullscreenImage(
                            context,
                            previewImageProvider,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          child: const Padding(
                            padding: EdgeInsets.all(10),
                            child: Icon(
                              Icons.fullscreen_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(24.0),
              child: Container(
                height: 24.0,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24.0)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    style.getName(languageCode),
                    style: GoogleFonts.montserrat(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                        letterSpacing: -0.3),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colors.secondary.withValues(alpha: 0.9),
                              colors.accent.withValues(alpha: 0.8)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                                color: colors.secondary.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 3))
                          ],
                        ),
                        child: Text(
                          '\$${style.priceUSD.toStringAsFixed(2)} /m',
                          style: GoogleFonts.inter(
                              fontSize: 15,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    loc.t('description'),
                    style: GoogleFonts.montserrat(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                        letterSpacing: -0.2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    style.getDescription(languageCode),
                    style: GoogleFonts.inter(
                        fontSize: 15, color: colors.textSecondary, height: 1.6),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
