import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_localizations.dart';
import '../../core/providers/curtain_provider.dart';
import '../../core/services/storage_service.dart';
import '../../services/supabase_service.dart';

// Calculator Screen with AUTO-CALCULATE and dropdown
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _fullnessController = TextEditingController();

  String? _selectedStyleId;
  double _totalMeters = 0.0;
  double _totalPriceUSD = 0.0;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _widthController.addListener(_autoCalculate);
    _heightController.addListener(_autoCalculate);
    _fullnessController.addListener(_autoCalculate);
  }

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    _fullnessController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final defaultFullness = await StorageService.getDefaultFullness();
    if (mounted) {
      setState(() {
        _fullnessController.text = defaultFullness.toString();
      });
    }
  }

  CurtainStyle? get _selectedStyle {
    if (_selectedStyleId == null) return null;
    try {
      return CurtainCatalog.of(context).curtainStyles.firstWhere((s) => s.id == _selectedStyleId);
    } catch (e) {
      return null;
    }
  }

  void _autoCalculate() {
    final width = double.tryParse(_widthController.text) ?? 0;
    final height = double.tryParse(_heightController.text) ?? 0;
    final fullness = double.tryParse(_fullnessController.text) ?? 2.0;

    if (width > 0 && height > 0 && _selectedStyle != null) {
      setState(() {
        _totalMeters = (width * fullness) * height;
        _totalPriceUSD = _totalMeters * _selectedStyle!.priceUSD;
      });
    } else {
      setState(() {
        _totalMeters = 0;
        _totalPriceUSD = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(AppLocale.of(context).languageCode);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Text(
          loc.t('curtain_calculator'),
          style: GoogleFonts.montserrat(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1.2,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          loc.t('calculator_subtitle'),
          style: GoogleFonts.inter(
            fontSize: 14,
            color: Colors.white.withOpacity(0.55),
            fontWeight: FontWeight.w400,
            letterSpacing: 0.15,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          loc.t('select_style'),
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.9),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.secondary.withOpacity(0.2), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedStyleId,
              hint: Text(
                loc.t('choose_style'),
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              isExpanded: true,
              dropdownColor: AppColors.cardBg,
              icon: Icon(Icons.keyboard_arrow_down, color: AppColors.secondary),
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              items: CurtainCatalog.of(context).curtainStyles.map((style) {
                return DropdownMenuItem<String>(
                  value: style.id,
                  child: Text(
                    '${style.name} - \$${style.priceUSD}/m',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStyleId = value;
                  _autoCalculate();
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 30),
        Text(loc.t('window_measurements'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 15),
        _buildTextField(controller: _widthController, label: loc.t('window_width'), hint: 'e.g., 3.0'),
        const SizedBox(height: 15),
        _buildTextField(controller: _heightController, label: loc.t('window_height'), hint: 'e.g., 2.5'),
        const SizedBox(height: 15),
        _buildTextField(controller: _fullnessController, label: loc.t('fullness_coefficient'), hint: '2.0'),
        const SizedBox(height: 10),
        Text(loc.t('fullness_info'), style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.5))),
        if (_totalMeters > 0) ...[
          const SizedBox(height: 32),
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.secondary.withOpacity(0.18),
                  AppColors.accent.withOpacity(0.12),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.secondary.withOpacity(0.35),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withOpacity(0.2),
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
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBg.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        'USD',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                Divider(color: Colors.white.withOpacity(0.15), height: 32, thickness: 1),
                _buildResultRow(loc.t('total_fabric'), '${_totalMeters.toStringAsFixed(2)} m²'),
                const SizedBox(height: 12),
                _buildResultRow(
                  loc.t('price_per_meter'),
                  '\$${_selectedStyle!.priceUSD.toStringAsFixed(2)}',
                ),
                Divider(color: Colors.white.withOpacity(0.15), height: 28, thickness: 1),
                _buildResultRow(
                  loc.t('total_cost'),
                  '\$${_totalPriceUSD.toStringAsFixed(2)}',
                  isTotal: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required String hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.9),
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
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.3),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              filled: true,
              fillColor: AppColors.cardBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.08), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.secondary, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultRow(String label, String value, {bool isTotal = false}) {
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
              color: Colors.white.withOpacity(isTotal ? 0.95 : 0.7),
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.montserrat(
              color: Colors.white,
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
