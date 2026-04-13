import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_localizations.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/providers/curtain_provider.dart';
import '../../services/supabase_service.dart';
import '../../widgets/curtain_image.dart';

// Calculator Screen with AUTO-CALCULATE and dropdown
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => CalculatorScreenState();
}

class CalculationItem {
  final String id = UniqueKey().toString();
  String? selectedStyleId;
  final TextEditingController widthController = TextEditingController();
  final TextEditingController heightController = TextEditingController();

  double meters = 0.0;
  double priceUSD = 0.0;

  void dispose() {
    widthController.dispose();
    heightController.dispose();
  }
}

enum CalculationBasis { width, height }

class CalculatorScreenState extends State<CalculatorScreen> {
  final List<CalculationItem> _items = [];
  static const double _tulleWidthMultiplier = 3.0;
  static const List<String> _tulleCatalogKeywords = [
    'тюл',
    'tyul',
    'тюли',
    'tulle',
    'sheer',
  ];
  static const List<String> _zashitkaCatalogKeywords = [
    'зашит',
    'zashit',
  ];

  double _totalMeters = 0.0;
  double _totalPriceUSD = 0.0;
  List<CurtainStyle> _availableStyles = const [];
  List<Catalog> _availableCatalogs = const [];
  Map<String, CurtainStyle> _styleById = const <String, CurtainStyle>{};
  Map<int, Catalog> _catalogById = const <int, Catalog>{};
  Map<String, CalculationBasis> _calculationBasisByStyleId =
      const <String, CalculationBasis>{};
  Set<String> _tulleStyleIds = const <String>{};

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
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
      // Quietly fail
    }
  }

  @override
  void initState() {
    super.initState();
    if (_items.isEmpty) {
      _addNewItem();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final catalog = CurtainCatalog.of(context);
    if (identical(_availableStyles, catalog.curtainStyles) &&
        identical(_availableCatalogs, catalog.catalogs)) {
      return;
    }

    _availableStyles = catalog.curtainStyles;
    _availableCatalogs = catalog.catalogs;
    _catalogById = {
      for (final availableCatalog in _availableCatalogs)
        availableCatalog.id: availableCatalog,
    };
    _styleById = {
      for (final style in _availableStyles) style.id: style,
    };

    final calculationBasisByStyleId = <String, CalculationBasis>{};
    final tulleStyleIds = <String>{};

    for (final style in _availableStyles) {
      final normalizedNames = _catalogById[style.catalogId]
              ?.names
              .values
              .map((name) => name.toLowerCase().trim())
              .where((name) => name.isNotEmpty)
              .toList(growable: false) ??
          const <String>[];

      final isTulle = normalizedNames.any(
        (name) => _tulleCatalogKeywords.any(name.contains),
      );
      final isZashitka = normalizedNames.any(
        (name) => _zashitkaCatalogKeywords.any(name.contains),
      );

      if (isTulle) {
        tulleStyleIds.add(style.id);
      }

      calculationBasisByStyleId[style.id] = isTulle || isZashitka
          ? CalculationBasis.width
          : CalculationBasis.height;
    }

    _tulleStyleIds = tulleStyleIds;
    _calculationBasisByStyleId = calculationBasisByStyleId;
    _recalculateTotals(notify: false);
  }

  @override
  void dispose() {
    for (var item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void addItem({CurtainStyle? style}) {
    final newItem = CalculationItem();
    newItem.selectedStyleId = style?.id;
    newItem.widthController.addListener(_autoCalculate);
    newItem.heightController.addListener(_autoCalculate);
    if (mounted) {
      setState(() {
        _items.add(newItem);
        _recalculateTotals(notify: false);
      });
    }
  }

  void selectStyle(CurtainStyle style) {
    CalculationItem? target;
    for (final item in _items) {
      if (item.selectedStyleId == null) {
        target = item;
        break;
      }
    }

    final selectedItem = target;
    if (selectedItem == null) {
      addItem(style: style);
      return;
    }

    setState(() {
      selectedItem.selectedStyleId = style.id;
      _recalculateTotals(notify: false);
    });
  }

  void _addNewItem() {
    addItem();
  }

  void _removeItem(int index) {
    if (_items.length <= 1) return; // Keep at least one
    final item = _items[index];
    item.widthController.removeListener(_autoCalculate);
    item.heightController.removeListener(_autoCalculate);
    item.dispose();
    if (mounted) {
      setState(() {
        _items.removeAt(index);
        _recalculateTotals(notify: false);
      });
    }
  }

  CurtainStyle? _getStyle(String? styleId) {
    if (styleId == null) return null;
    return _styleById[styleId];
  }

  bool _isTulleStyle(CurtainStyle style) {
    return _tulleStyleIds.contains(style.id);
  }

  CalculationBasis _getCalculationBasis(CurtainStyle style) {
    return _calculationBasisByStyleId[style.id] ?? CalculationBasis.height;
  }

  double _getMeasuredMeters(CurtainStyle style, double width, double height) {
    switch (_getCalculationBasis(style)) {
      case CalculationBasis.width:
        return _isTulleStyle(style) ? width * _tulleWidthMultiplier : width;
      case CalculationBasis.height:
        return height;
    }
  }

  String _getCalculationBasisLabel(
    CurtainStyle style,
    AppLocalizations loc,
  ) {
    switch (_getCalculationBasis(style)) {
      case CalculationBasis.width:
        return _isTulleStyle(style)
            ? loc.t('priced_by_width')
            : loc.t('priced_by_width_plain');
      case CalculationBasis.height:
        return loc.t('priced_by_height');
    }
  }

  TextEditingController _getMeasurementController(
    CalculationItem item,
    CalculationBasis basis,
  ) {
    switch (basis) {
      case CalculationBasis.width:
        return item.widthController;
      case CalculationBasis.height:
        return item.heightController;
    }
  }

  String _getMeasurementLabel(
    CalculationBasis basis,
    AppLocalizations loc,
  ) {
    switch (basis) {
      case CalculationBasis.width:
        return loc.t('window_width');
      case CalculationBasis.height:
        return loc.t('window_height');
    }
  }

  String _getMeasurementHint(CalculationBasis basis) {
    switch (basis) {
      case CalculationBasis.width:
        return '3.0';
      case CalculationBasis.height:
        return '2.5';
    }
  }

  bool _handleStylePickerScroll(
    ScrollNotification notification,
    CurtainCatalogController catalog,
  ) {
    if (notification.metrics.pixels >=
        notification.metrics.maxScrollExtent - 240) {
      catalog.loadMore();
    }

    return false;
  }

  void _autoCalculate() {
    _recalculateTotals();
  }

  void _recalculateTotals({bool notify = true}) {
    double tempTotalMeters = 0.0;
    double tempTotalPrice = 0.0;

    for (var item in _items) {
      final width = double.tryParse(item.widthController.text) ?? 0;
      final height = double.tryParse(item.heightController.text) ?? 0;
      final style = _getStyle(item.selectedStyleId);

      if (style != null) {
        item.meters = _getMeasuredMeters(style, width, height);
        item.priceUSD = item.meters * style.priceUSD;
      } else {
        item.meters = 0;
        item.priceUSD = 0;
      }

      tempTotalMeters += item.meters;
      tempTotalPrice += item.priceUSD;
    }

    if (!mounted || !notify) {
      _totalMeters = tempTotalMeters;
      _totalPriceUSD = tempTotalPrice;
      return;
    }

    setState(() {
      _totalMeters = tempTotalMeters;
      _totalPriceUSD = tempTotalPrice;
    });
  }

  Future<CurtainStyle?> _showStylePicker({
    required CalculationItem item,
    required AppLocalizations loc,
    required AppColorScheme colors,
  }) {
    return showModalBottomSheet<CurtainStyle>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.35,
          maxChildSize: 0.92,
          builder: (context, controller) {
            final catalog = CurtainCatalog.of(context);
            final styles = catalog.curtainStyles;

            return Container(
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.12),
                    blurRadius: 30,
                    offset: const Offset(0, -10),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.textSecondary.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              loc.t('select_style'),
                              style: GoogleFonts.montserrat(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.close_rounded,
                                color: colors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: NotificationListener<ScrollNotification>(
                        onNotification: (notification) =>
                            _handleStylePickerScroll(notification, catalog),
                        child: styles.isEmpty && catalog.isLoading
                            ? Center(
                                child: CircularProgressIndicator(
                                  color: colors.secondary,
                                ),
                              )
                            : ListView.separated(
                                controller: controller,
                                padding:
                                    const EdgeInsets.fromLTRB(20, 6, 20, 24),
                                itemBuilder: (context, index) {
                                  if (index == styles.length) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          color: colors.secondary,
                                          strokeWidth: 2.4,
                                        ),
                                      ),
                                    );
                                  }

                                  final style = styles[index];
                                  final isSelected =
                                      item.selectedStyleId == style.id;
                                  return Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: () =>
                                          Navigator.pop(context, style),
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? colors.secondary
                                                  .withValues(alpha: 0.16)
                                              : colors.cardBg,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: isSelected
                                                ? colors.secondary
                                                    .withValues(alpha: 0.5)
                                                : colors.primary
                                                    .withValues(alpha: 0.08),
                                            width: 1,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              child: SizedBox(
                                                width: 64,
                                                height: 64,
                                                child: CurtainImage(
                                                  imageUrl: style.thumbnailUrl,
                                                  fit: BoxFit.cover,
                                                  targetWidth: 64,
                                                  targetHeight: 64,
                                                  iconSize: 26,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    style.getName(
                                                        loc.languageCode),
                                                    style: GoogleFonts.inter(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: colors.textPrimary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Text(
                                                    '\$${style.priceUSD.toStringAsFixed(2)} /m | ${_getCalculationBasisLabel(style, loc)}',
                                                    style: GoogleFonts.inter(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: colors.secondary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            if (isSelected)
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: colors.secondary
                                                      .withValues(alpha: 0.2),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: Icon(
                                                  Icons.check_rounded,
                                                  color: colors.secondary,
                                                  size: 20,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemCount: styles.length +
                                    (catalog.isLoadingMore ? 1 : 0),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);
    final colors = ThemeProvider.of(context).colors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
          children: [
            Text(
              loc.t('curtain_calculator'),
              style: GoogleFonts.montserrat(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
                height: 1.2,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              loc.t('calculator_subtitle'),
              style: GoogleFonts.inter(
                fontSize: 14,
                color: colors.textSecondary,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.15,
              ),
            ),
            const SizedBox(height: 28),
            const SizedBox(height: 24),
            ..._items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return _buildCalculatorCard(index, item, loc, colors);
            }).toList(),
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  _dismissKeyboard();
                  _addNewItem();
                },
                icon: Icon(Icons.add_circle_outline_rounded,
                    color: colors.secondary, size: 22),
                label: Text(
                  loc.t('add_curtain'),
                  style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.secondary),
                ),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  backgroundColor: colors.secondary.withValues(alpha: 0.1),
                ),
              ),
            ),
            if (_totalMeters > 0) ...[
              const SizedBox(height: 32),
              AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.secondary.withValues(alpha: 0.25),
                      colors.accent.withValues(alpha: 0.15),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.secondary.withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.secondary.withValues(alpha: 0.2),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.t('results'),
                          style: GoogleFonts.montserrat(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: colors.background.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            'USD',
                            style: GoogleFonts.inter(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Divider(
                        color: colors.primary.withValues(alpha: 0.15),
                        height: 32,
                        thickness: 1),
                    _buildResultRow(loc.t('total_fabric'),
                        '${_totalMeters.toStringAsFixed(2)} m', colors),
                    Divider(
                        color: colors.primary.withValues(alpha: 0.15),
                        height: 28,
                        thickness: 1),
                    _buildResultRow(
                      loc.t('total_cost'),
                      '\$${_totalPriceUSD.toStringAsFixed(2)}',
                      colors,
                      isTotal: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Contact Us Card
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _makePhoneCall('+998981230094'),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colors.cardBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: colors.secondary.withValues(alpha: 0.12)),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.phone_rounded,
                              color: colors.secondary, size: 22),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                loc.t('contact_us'),
                                style: GoogleFonts.inter(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '+998 98 123 00 94',
                                style: GoogleFonts.inter(
                                  color: colors.textSecondary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded,
                            color: colors.textSecondary.withValues(alpha: 0.3),
                            size: 16),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatorCard(int index, CalculationItem item,
      AppLocalizations loc, AppColorScheme colors) {
    final selectedStyle = _getStyle(item.selectedStyleId);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.cardBg,
        borderRadius: BorderRadius.circular(24),
        border:
            Border.all(color: colors.primary.withValues(alpha: 0.04), width: 1),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${loc.t("curtain")} ${index + 1}',
                style: GoogleFonts.montserrat(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary),
              ),
              if (_items.length > 1)
                IconButton(
                  onPressed: () {
                    _dismissKeyboard();
                    _removeItem(index);
                  },
                  icon: Icon(Icons.close_rounded,
                      color: colors.textSecondary.withValues(alpha: 0.5),
                      size: 24),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  splashRadius: 24,
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(loc.t('select_style'),
              style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary.withValues(alpha: 0.9))),
          const SizedBox(height: 12),
          _buildStyleSelector(item, loc, colors),
          const SizedBox(height: 20),
          if (selectedStyle == null)
            Row(
              children: [
                Expanded(
                    child: _buildTextField(
                        controller: item.widthController,
                        label: loc.t('window_width'),
                        hint: '3.0',
                        colors: colors)),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildTextField(
                        controller: item.heightController,
                        label: loc.t('window_height'),
                        hint: '2.5',
                        colors: colors)),
              ],
            )
          else
            _buildTextField(
              controller: _getMeasurementController(
                item,
                _getCalculationBasis(selectedStyle),
              ),
              label: _getMeasurementLabel(
                _getCalculationBasis(selectedStyle),
                loc,
              ),
              hint: _getMeasurementHint(_getCalculationBasis(selectedStyle)),
              colors: colors,
            ),
          if (selectedStyle != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colors.secondary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.secondary.withValues(alpha: 0.14),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.straighten_rounded,
                    size: 18,
                    color: colors.secondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _getCalculationBasisLabel(selectedStyle, loc),
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (item.priceUSD > 0) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '\$${item.priceUSD.toStringAsFixed(2)}',
                style: GoogleFonts.montserrat(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.secondary),
              ),
            )
          ]
        ],
      ),
    );
  }

  Widget _buildStyleSelector(
      CalculationItem item, AppLocalizations loc, AppColorScheme colors) {
    final selectedStyle = _getStyle(item.selectedStyleId);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          _dismissKeyboard();
          final style =
              await _showStylePicker(item: item, loc: loc, colors: colors);
          if (style != null && mounted) {
            setState(() {
              item.selectedStyleId = style.id;
              _recalculateTotals(notify: false);
            });
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: colors.secondary.withValues(alpha: 0.15), width: 1),
          ),
          child: Row(
            children: [
              if (selectedStyle != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: CurtainImage(
                      imageUrl: selectedStyle.thumbnailUrl,
                      fit: BoxFit.cover,
                      targetWidth: 48,
                      targetHeight: 48,
                      iconSize: 22,
                    ),
                  ),
                )
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: colors.primary.withValues(alpha: 0.08)),
                  ),
                  child: Icon(Icons.layers_rounded,
                      color: colors.textSecondary.withValues(alpha: 0.5),
                      size: 22),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedStyle?.getName(loc.languageCode) ??
                          loc.t('choose_style'),
                      style: GoogleFonts.inter(
                        color: selectedStyle != null
                            ? colors.textPrimary
                            : colors.textSecondary.withValues(alpha: 0.7),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (selectedStyle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '\$${selectedStyle.priceUSD.toStringAsFixed(2)} /m | ${_getCalculationBasisLabel(selectedStyle, loc)}',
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
              Icon(Icons.keyboard_arrow_down_rounded,
                  color: colors.secondary, size: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      {required TextEditingController controller,
      required String label,
      required String hint,
      required AppColorScheme colors}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: colors.textPrimary.withValues(alpha: 0.9),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _dismissKeyboard(),
            onTapOutside: (_) => _dismissKeyboard(),
            style: GoogleFonts.inter(
              color: colors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                color: colors.textSecondary.withValues(alpha: 0.4),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              filled: true,
              fillColor: colors.cardBg,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                    color: colors.primary.withValues(alpha: 0.08), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: colors.secondary, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultRow(String label, String value, AppColorScheme colors,
      {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: colors.textPrimary.withValues(alpha: isTotal ? 0.95 : 0.7),
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.montserrat(
              color: colors.textPrimary,
              fontSize: isTotal ? 28 : 16,
              fontWeight: FontWeight.w700,
              letterSpacing: isTotal ? -0.5 : 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
