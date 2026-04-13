import 'package:flutter/material.dart';

class AppLocalizations {
  final String languageCode;

  AppLocalizations(this.languageCode);

  static const String fallbackLanguageCode = 'uz';
  static const List<String> supportedLanguageCodes = ['uz', 'ru'];
  static const Map<String, String> languageLabels = {
    'uz': '🇺🇿 O\'zbek',
    'ru': '🇷🇺 Русский',
  };

  static final Map<String, Map<String, String>> _translations = {
    'ru': {
      'app_title': 'NeoShtor',
      'home_decor': 'Профессиональный Дизайн',
      'explore_styles': 'Изучите Стили Штор',
      'explore_subtitle': 'Просмотрите нашу коллекцию',
      'calculate_needs': 'Рассчитайте Потребности',
      'calculate_subtitle': 'Измерьте и рассчитайте требования',
      'get_started': 'Начать',
      'get_started_subtitle': 'Найдите идеальные шторы',
      'next': 'Далее',
      'catalog': 'Каталог',
      'calculate': 'Расчет',
      'saved': 'Сохранено',
      'settings': 'Настройки',
      'curtain_catalog': 'Каталог Штор',
      'explore_premium': 'Премиум коллекция',
      'all': 'Все',
      'neoclassic': 'Неоклассика',
      'classic': 'Классика',
      'hitech': 'Хай-тек',
      'luxury': 'Люкс',
      'description': 'Описание',
      'features': 'Особенности',
      'curtain_calculator': 'Калькулятор Штор',
      'calculator_subtitle': 'Рассчитайте ткани',
      'select_style': 'Выберите Стиль',
      'choose_style': 'Выберите стиль',
      'window_measurements': 'Размеры Окна',
      'window_width': 'Ширина (метры)',
      'window_height': 'Высота (метры)',
      'fullness_coefficient': 'Коэффициент',
      'fullness_hint': '2.0 (стандарт)',
      'fullness_info': '1.5 = Легкая, 2.0 = Стандарт, 2.5 = Полная',
      'results': 'Результаты',
      'total_fabric': 'Всего Ткани',
      'price_per_meter': 'Цена за метр',
      'priced_by_height': 'Расчет по высоте',
      'priced_by_width_plain': 'Расчет по ширине',
      'priced_by_width': 'Расчет по ширине x3',
      'total_cost': 'Общая Стоимость',
      'save_calculation': 'Сохранить',
      'no_saved': 'Сохраненных расчетов пока нет',
      'go_calculator': 'Перейдите в Калькулятор',
      'saved_calculations': 'Сохраненные Расчеты',
      'settings_title': 'Настройки',
      'contact_us': 'Связаться с нами',
      'my_calculations': 'Мои Расчеты',
      'currency_settings': 'Валюта',
      'default_fullness': 'Пышность',
      'language_settings': 'Язык',
      'about': 'О Приложении',
      'clear_all_data': 'Очистить Данные',
      'delete_saved': 'Удалить расчеты',
      'exchange_rate': 'Курс',
      'tap_currency': 'Изменить',
      'preferred_currency': 'Валюта',
      'exchange_rate_label': 'Курс (1 USD = ? UZS)',
      'cancel': 'Отмена',
      'save': 'Сохранить',
      'currency_saved': '✓ Сохранено',
      'fullness_saved': '✓ Сохранено',
      'language_saved': '✓ Язык изменен',
      'clear_data_title': 'Очистить?',
      'clear_data_message': 'Это удалит все расчеты',
      'clear_all': 'Очистить',
      'all_data_cleared': 'Удалено',
      'calculation_saved': '✓ Сохранено!',
      'calculation_deleted': 'Удалено',
      'calculate_first': 'Введите размеры',
      'search_curtains': 'Поиск...',
      'search_designs': 'Поиск штор',
      'version': 'Версия 1.0.0',
      'usd_preferred': 'USD',
      'uzs_preferred': 'UZS',
      'light_airy': '1.0-1.7: Легкая',
      'standard': '1.8-2.2: Стандарт',
      'full_luxurious': '2.3-3.0: Роскошная',
      'today': 'Сегодня',
      'yesterday': 'Вчера',
      'days_ago': 'дней назад',
      'window_size': 'Размер',
      'fullness': 'Пышность',
      'select_language': 'Выберите Язык',
      'neoclassic_desc': 'Роскошные ткани',
      'classic_desc': 'Традиционные узоры',
      'hitech_desc': 'Умная ткань',
      'baroque_desc': 'Барочный стиль',
      'contemporary_desc': 'Современная эстетика',
      'victorian_desc': 'Викторианский дизайн',
      'artdeco_desc': 'Геометрические узоры',
      'industrial_desc': 'Городской стиль',
      'enter_measurements_first': 'Введите размеры сначала',
      'language_updated': 'Язык обновлён',
      'dark_mode': 'Тёмная тема',
      'light_mode': 'Светлая тема',
      // Multi-Curtain
      'add_curtain': 'Добавить еще одну штору',
      'curtain': 'Штора',
    },
    'uz': {
      'app_title': 'NeoShtor',
      'home_decor': 'Professional Dizayn',
      'explore_styles': 'Parda Uslublari',
      'explore_subtitle': 'Kolleksiyani ko\'ring',
      'calculate_needs': 'Hisoblash',
      'calculate_subtitle': 'Mato hisoblang',
      'get_started': 'Boshlash',
      'get_started_subtitle': 'Pardalarni toping',
      'next': 'Keyingisi',
      'catalog': 'Katalog',
      'calculate': 'Hisoblash',
      'saved': 'Saqlangan',
      'settings': 'Sozlamalar',
      'curtain_catalog': 'Katalog',
      'explore_premium': 'Premium',
      'all': 'Hammasi',
      'neoclassic': 'Neoklassik',
      'classic': 'Klassik',
      'hitech': 'Hi-Tech',
      'luxury': 'Hashamat',
      'description': 'Tavsif',
      'features': 'Xususiyatlar',
      'curtain_calculator': 'Kalkulyator',
      'calculator_subtitle': 'Mato hisoblang',
      'select_style': 'Uslub',
      'choose_style': 'Uslubni tanlang',
      'window_measurements': 'O\'lchamlar',
      'window_width': 'Kengligi (metr)',
      'window_height': 'Balandligi (metr)',
      'fullness_coefficient': 'Koeffitsient',
      'fullness_hint': '2.0 (standart)',
      'fullness_info': '1.5 = Engil, 2.0 = Standart, 2.5 = To\'liq',
      'results': 'Natijalar',
      'total_fabric': 'Jami',
      'price_per_meter': 'Metr narxi',
      'priced_by_height': 'Balandlik bo\'yicha hisob',
      'priced_by_width_plain': 'Kenglik bo\'yicha hisob',
      'priced_by_width': 'Kenglik bo\'yicha hisob x3',
      'total_cost': 'Umumiy, Hammasi',
      'save_calculation': 'Saqlash',
      'no_saved': 'Yo\'q',
      'go_calculator': 'Kalkulyatorga',
      'saved_calculations': 'Saqlangan',
      'settings_title': 'Sozlamalar',
      'contact_us': 'Biz bilan bog\'lanish',
      'my_calculations': 'Hisob-kitoblarim',
      'currency_settings': 'Valyuta',
      'default_fullness': 'To\'liqlik',
      'language_settings': 'Til',
      'about': 'Haqida',
      'clear_all_data': 'O\'chirish',
      'delete_saved': 'O\'chirish',
      'exchange_rate': 'Kurs',
      'tap_currency': 'O\'zgartirish',
      'preferred_currency': 'Valyuta',
      'exchange_rate_label': 'Kurs (1 USD = ? UZS)',
      'cancel': 'Bekor',
      'save': 'Saqlash',
      'currency_saved': '✓ Saqlandi',
      'fullness_saved': '✓ Saqlandi',
      'language_saved': '✓ Til o\'zgartirildi',
      'clear_data_title': 'O\'chirish?',
      'clear_data_message': 'Hisob-kitoblar o\'chiriladi',
      'clear_all': 'O\'chirish',
      'all_data_cleared': 'O\'chirildi',
      'calculation_saved': '✓ Saqlandi!',
      'calculation_deleted': 'O\'chirildi',
      'calculate_first': 'O\'lchamlarni kiriting',
      'search_curtains': 'Qidirish...',
      'search_designs': 'Qidirish',
      'version': 'Versiya 1.0.0',
      'usd_preferred': 'USD',
      'uzs_preferred': 'UZS',
      'light_airy': '1.0-1.7: Engil',
      'standard': '1.8-2.2: Standart',
      'full_luxurious': '2.3-3.0: To\'liq',
      'today': 'Bugun',
      'yesterday': 'Kecha',
      'days_ago': 'kun oldin',
      'window_size': 'O\'lcham',
      'fullness': 'To\'liqlik',
      'select_language': 'Tilni Tanlang',
      'neoclassic_desc': 'Hashamatli',
      'classic_desc': 'Klassik',
      'hitech_desc': 'Aqlli mato',
      'baroque_desc': 'Barok',
      'contemporary_desc': 'Zamonaviy',
      'victorian_desc': 'Viktoriya',
      'artdeco_desc': 'Geometrik',
      'industrial_desc': 'Shahar',
      'enter_measurements_first': 'O\'lchamlarni kiriting',
      'language_updated': 'Til yangilandi',
      'dark_mode': 'Tungi rejim',
      'light_mode': 'Kunduzgi rejim',
      'add_curtain': 'Boshqa parda qo\'shish',
      'curtain': 'Parda',
    },
  };

  static String normalizeLanguageCode(String? code) {
    if (supportedLanguageCodes.contains(code)) {
      return code!;
    }

    return fallbackLanguageCode;
  }

  String t(String key) {
    final normalizedCode = normalizeLanguageCode(languageCode);
    return _translations[normalizedCode]?[key] ??
        _translations[fallbackLanguageCode]![key]!;
  }
}

class AppLocale extends InheritedWidget {
  final String languageCode;
  final void Function(String code) setLanguage;
  final ValueNotifier<int>? savedRefreshTrigger;

  const AppLocale({
    Key? key,
    required this.languageCode,
    required this.setLanguage,
    this.savedRefreshTrigger,
    required Widget child,
  }) : super(key: key, child: child);

  static AppLocale of(BuildContext context) {
    final locale = context.dependOnInheritedWidgetOfExactType<AppLocale>();
    assert(
        locale != null, 'AppLocale not found. Wrap your app with AppLocale.');
    return locale!;
  }

  @override
  bool updateShouldNotify(AppLocale oldWidget) =>
      languageCode != oldWidget.languageCode;
}
