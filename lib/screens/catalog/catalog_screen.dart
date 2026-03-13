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

  List<CurtainStyle> get filteredStyles {
    final styles = CurtainCatalog.of(context).curtainStyles;
    if (_selectedCatalogId == -1) return styles;
    return styles.where((style) => style.catalogId == _selectedCatalogId).toList();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(AppLocale.of(context).languageCode);
    final colors = ThemeProvider.of(context).colors;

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
                        ...CurtainCatalog.of(context).catalogs.map((cat) => 
                          _buildFilterChip(cat.getName(loc.languageCode), cat.id, colors)
                        ).toList(),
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
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.72, crossAxisSpacing: 14, mainAxisSpacing: 14),
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  final style = filteredStyles[index];
                  return CurtainCard(style: style, onSwitchToCalculator: widget.onSwitchToCalculator);
                },
                childCount: filteredStyles.length,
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedCatalogId = catalogId),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                colors: [colors.secondary, colors.secondary.withOpacity(0.85)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
                  : null,
              color: isSelected ? null : colors.cardBg.withOpacity(0.6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? colors.secondary : colors.primary.withOpacity(0.08),
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: isSelected ? [BoxShadow(color: colors.secondary.withOpacity(0.25), blurRadius: 10, offset: const Offset(0, 3))] : null,
            ),
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: isSelected ? Colors.white : colors.textPrimary.withOpacity(0.75),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
