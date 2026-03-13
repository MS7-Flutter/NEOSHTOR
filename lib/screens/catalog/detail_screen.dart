import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/theme_provider.dart';
import '../../core/utils/app_localizations.dart';
import '../../services/supabase_service.dart';

// Detail Screen
class DetailScreen extends StatelessWidget {
  final CurtainStyle style;
  final String languageCode;
  final Function(CurtainStyle? style)? onSwitchToCalculator;

  const DetailScreen({Key? key, required this.style, required this.languageCode, this.onSwitchToCalculator}) : super(key: key);

@override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(languageCode);
    final colors = ThemeProvider.of(context).colors;

    return Scaffold(
      backgroundColor: colors.background,
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom > 0 ? MediaQuery.of(context).padding.bottom : 20),
        decoration: BoxDecoration(
          color: colors.background,
          boxShadow: [
            BoxShadow(
              color: colors.primary.withOpacity(0.05),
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
                  colors: [colors.secondary, colors.secondary.withOpacity(0.85)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: colors.secondary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.calculate_rounded, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Text(
                    loc.t('calculate'),
                    style: GoogleFonts.inter(fontSize: 17, color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.3),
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
                color: colors.primary.withOpacity(0.5),
                borderRadius: BorderRadius.circular(14),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                style.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: colors.cardBg, child: Icon(Icons.image, size: 80, color: colors.textSecondary.withOpacity(0.3))),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(24.0),
              child: Container(
                height: 24.0,
                decoration: BoxDecoration(
                  color: colors.background,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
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
                    style.name,
                    style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.w700, color: colors.textPrimary, letterSpacing: -0.3),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [colors.secondary.withOpacity(0.9), colors.accent.withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: colors.secondary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                        ),
                        child: Text(
                          '\$${style.priceUSD.toStringAsFixed(2)} /m',
                          style: GoogleFonts.inter(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    loc.t('description'),
                    style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600, color: colors.textPrimary, letterSpacing: -0.2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    style.description,
                    style: GoogleFonts.inter(fontSize: 15, color: colors.textSecondary, height: 1.6),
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
