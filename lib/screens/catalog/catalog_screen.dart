import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_localizations.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/providers/curtain_provider.dart';
import '../../services/supabase_service.dart';
import '../../widgets/curtain_card.dart';
import '../../widgets/curtain_image.dart';

// Catalog Screen
class CatalogScreen extends StatefulWidget {
  final Function(CurtainStyle? style)? onSwitchToCalculator;

  const CatalogScreen({Key? key, this.onSwitchToCalculator}) : super(key: key);

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  int _selectedCatalogId = -1; // -1 for 'All'
  final Set<String> _precachedGridImages = <String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheGridImages();
  }

  List<CurtainStyle> get filteredStyles {
    final styles = CurtainCatalog.of(context).curtainStyles;
    if (_selectedCatalogId == -1) return styles;
    return styles
        .where((style) => style.catalogId == _selectedCatalogId)
        .toList();
  }

  void _precacheGridImages() {
    final styles = CurtainCatalog.of(context).curtainStyles;
    if (styles.isEmpty) return;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final gridItemWidth = (screenWidth - 46) / 2;
    final gridItemHeight = gridItemWidth / 0.72;
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);

    final missingStyles = styles.where((style) {
      final cacheKey =
          '${style.imageUrl}@${gridItemWidth.round()}x${gridItemHeight.round()}';
      return _precachedGridImages.add(cacheKey);
    }).toList(growable: false);

    if (missingStyles.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      for (final style in missingStyles) {
        final provider = buildCurtainImageProvider(
          imageUrl: style.imageUrl,
          devicePixelRatio: devicePixelRatio,
          targetWidth: gridItemWidth,
          targetHeight: gridItemHeight,
        );
        await precacheImage(provider, context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(AppLocale.of(context).languageCode);
    final colors = ThemeProvider.of(context).colors;
    final visibleStyles = filteredStyles;

    return RefreshIndicator(
      onRefresh: CurtainCatalog.of(context).reload,
      color: colors.secondary,
      backgroundColor: colors.cardBg,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.t('curtain_catalog'),
                    style: GoogleFonts.montserrat(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                      height: 1.2,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    loc.t('explore_premium'),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.15,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(loc.t('all'), -1, colors),
                        ...CurtainCatalog.of(context)
                            .catalogs
                            .map((cat) => _buildFilterChip(
                                cat.getName(loc.languageCode), cat.id, colors))
                            .toList(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final style = visibleStyles[index];
                  return CurtainCard(
                    key: ValueKey(style.id),
                    style: style,
                    onSwitchToCalculator: widget.onSwitchToCalculator,
                  );
                },
                childCount: visibleStyles.length,
                findChildIndexCallback: (key) {
                  if (key is! ValueKey<String>) return null;
                  final index = visibleStyles
                      .indexWhere((style) => style.id == key.value);
                  return index == -1 ? null : index;
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, int catalogId, AppColorScheme colors) {
    final isSelected = _selectedCatalogId == catalogId;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () => setState(() => _selectedCatalogId = catalogId),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
                    colors: [
                      colors.secondary,
                      colors.secondary.withValues(alpha: 0.85)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isSelected ? null : colors.cardBg.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? colors.secondary
                  : colors.primary.withValues(alpha: 0.08),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        color: colors.secondary.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3))
                  ]
                : null,
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              color: isSelected
                  ? Colors.white
                  : colors.textPrimary.withValues(alpha: 0.75),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 13,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}
