import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_localizations.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/providers/curtain_provider.dart';
import '../../services/supabase_service.dart';
import '../../widgets/curtain_card.dart';

// Catalog Screen
class CatalogScreen extends StatefulWidget {
  final Function(CurtainStyle? style)? onSwitchToCalculator;

  const CatalogScreen({Key? key, this.onSwitchToCalculator}) : super(key: key);

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  int _selectedCatalogId = -1; // -1 for 'All'
  bool _isLoadMoreQueued = false;

  List<CurtainStyle> get filteredStyles {
    final styles = CurtainCatalog.of(context).curtainStyles;
    if (_selectedCatalogId == -1) return styles;
    return styles
        .where((style) => style.catalogId == _selectedCatalogId)
        .toList();
  }

  void _queueLoadMore(CurtainCatalogController catalog) {
    if (_isLoadMoreQueued ||
        catalog.isLoading ||
        catalog.isLoadingMore ||
        !catalog.hasMore) {
      return;
    }

    _isLoadMoreQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _isLoadMoreQueued = false;
      if (!mounted) return;
      await catalog.loadMore();
    });
  }

  void _maybeBackfillSelectedCatalog(
    CurtainCatalogController catalog,
    List<CurtainStyle> visibleStyles,
  ) {
    if (_selectedCatalogId == -1 || visibleStyles.isNotEmpty) {
      return;
    }

    _queueLoadMore(catalog);
  }

  bool _handleScrollNotification(
    ScrollNotification notification,
    CurtainCatalogController catalog,
  ) {
    if (notification.metrics.pixels >=
        notification.metrics.maxScrollExtent - 320) {
      _queueLoadMore(catalog);
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(AppLocale.of(context).languageCode);
    final colors = ThemeProvider.of(context).colors;
    final catalog = CurtainCatalog.of(context);
    final visibleStyles = filteredStyles;
    _maybeBackfillSelectedCatalog(catalog, visibleStyles);

    return RefreshIndicator(
      onRefresh: catalog.reload,
      color: colors.secondary,
      backgroundColor: colors.cardBg,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) =>
            _handleScrollNotification(notification, catalog),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 28, 10, 16),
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
                          ...catalog.catalogs.map((cat) => _buildFilterChip(
                              cat.getName(loc.languageCode), cat.id, colors))
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (catalog.isLoading && visibleStyles.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(
                    color: colors.secondary,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 120),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12),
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
            if (catalog.isLoadingMore)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 120),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: colors.secondary,
                      strokeWidth: 2.4,
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, int catalogId, AppColorScheme colors) {
    final isSelected = _selectedCatalogId == catalogId;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedCatalogId = catalogId);
          _maybeBackfillSelectedCatalog(
              CurtainCatalog.of(context), filteredStyles);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.secondary
                : colors.cardBg.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(16),
            border: isSelected
                ? null
                : Border.all(
                    color: colors.primary.withValues(alpha: 0.05),
                    width: 0.8,
                  ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                        color: colors.secondary.withValues(alpha: 0.18),
                        blurRadius: 12,
                        offset: const Offset(0, 4))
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
