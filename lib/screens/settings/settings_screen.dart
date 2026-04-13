import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/app_localizations.dart';
import '../../widgets/common/top_snackbar.dart';

// Settings Screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _showLanguageDialog() async {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);

    final colors = ThemeProvider.of(context).colors;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.cardBg,
        title: Text(loc.t('select_language'),
            style: TextStyle(color: colors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppLocalizations.supportedLanguageCodes
              .map(
                (code) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildLanguageOption(
                    AppLocalizations.languageLabels[code] ?? code,
                    code,
                    colors,
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _buildLanguageOption(
      String label, String code, AppColorScheme colors) {
    final locale = AppLocale.of(context);
    return ListTile(
      title: Text(label, style: TextStyle(color: colors.textPrimary)),
      tileColor: locale.languageCode == code
          ? colors.secondary.withValues(alpha: 0.3)
          : Colors.transparent,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
              color: locale.languageCode == code
                  ? colors.secondary
                  : Colors.transparent)),
      onTap: () {
        locale.setLanguage(code);
        Navigator.pop(context);

        final loc = AppLocalizations(code);
        TopSnackBar.success(
            context, loc.t('language_saved'), loc.t('language_updated'));
      },
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    try {
      if (!await launchUrl(launchUri)) {
        throw 'Could not launch $launchUri';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: ThemeProvider.of(context).colors.secondary,
            content: Text(
                '${AppLocalizations(AppLocale.of(context).languageCode).t('contact_us')}: $phoneNumber'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);
    final theme = ThemeProvider.of(context);
    final colors = theme.colors;
    final footerBottomSpacing = MediaQuery.paddingOf(context).bottom + 128;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              children: [
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colors.secondary.withValues(alpha: 0.85),
                              colors.accent.withValues(alpha: 0.8)
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: colors.secondary.withValues(alpha: 0.35),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(Icons.settings_rounded,
                            size: 52, color: colors.textPrimary),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        loc.t('settings_title'),
                        style: GoogleFonts.montserrat(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                _buildThemeToggle(loc, theme, colors),
                _buildOption(
                    Icons.language_rounded,
                    loc.t('language_settings'),
                    locale.languageCode.toUpperCase(),
                    _showLanguageDialog,
                    colors),
                _buildOption(
                    Icons.phone_rounded,
                    loc.t('contact_us'),
                    '+998 98 123 00 94',
                    () => _makePhoneCall('+998981230094'),
                    colors),
              ],
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: footerBottomSpacing),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const SizedBox(height: 40), // Minimum spacer
                Text(
                  'NeoShtor',
                  style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary.withValues(alpha: 0.4),
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '© 2025 MS7 DEV. All Rights Reserved',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary.withValues(alpha: 0.3),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThemeToggle(
      AppLocalizations loc, ThemeProvider theme, AppColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: colors.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.secondary.withValues(alpha: 0.12)),
          boxShadow: [
            BoxShadow(
                color: colors.primary.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: colors.secondary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                theme.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: colors.secondary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    theme.isDarkMode ? loc.t('dark_mode') : loc.t('light_mode'),
                    style: GoogleFonts.inter(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: theme.isDarkMode,
              onChanged: (_) => theme.toggleTheme(),
              activeThumbColor: colors.secondary,
              activeTrackColor: colors.secondary.withValues(alpha: 0.3),
              inactiveThumbColor: colors.textSecondary.withValues(alpha: 0.5),
              inactiveTrackColor: colors.primary.withValues(alpha: 0.1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(IconData icon, String title, String subtitle,
      VoidCallback onTap, AppColorScheme colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: colors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border:
                  Border.all(color: colors.secondary.withValues(alpha: 0.12)),
              boxShadow: [
                BoxShadow(
                    color: colors.primary.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: colors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: colors.secondary, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          letterSpacing: 0.2,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: GoogleFonts.inter(
                            color: colors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded,
                    color: colors.textSecondary.withValues(alpha: 0.45),
                    size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
