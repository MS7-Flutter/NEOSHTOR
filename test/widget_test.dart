import 'package:flutter_test/flutter_test.dart';

import 'package:curtain_app/core/utils/app_localizations.dart';

void main() {
  group('AppLocalizations', () {
    test('supports Uzbek and Russian labels', () {
      expect(AppLocalizations.supportedLanguageCodes, ['uz', 'ru']);
      expect(AppLocalizations.languageLabels['uz'], contains('O\'zbek'));
      expect(AppLocalizations.languageLabels['ru'], contains('Русский'));
    });

    test('normalizes unsupported languages to Uzbek fallback', () {
      expect(
        AppLocalizations.normalizeLanguageCode('en'),
        AppLocalizations.fallbackLanguageCode,
      );
      expect(
        AppLocalizations('en').t('app_title'),
        AppLocalizations(AppLocalizations.fallbackLanguageCode).t('app_title'),
      );
    });
  });
}
