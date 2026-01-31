import 'package:flutter/material.dart';
import '../../services/supabase_service.dart';

// Curtain Catalog Provider - Manages curtain styles and catalogs from Supabase
class CurtainCatalog extends InheritedWidget {
  final List<CurtainStyle> curtainStyles;
  final List<Catalog> catalogs;
  final bool isLoading;
  final String? error;
  final Future<void> Function() reload;

  const CurtainCatalog({
    Key? key,
    required this.curtainStyles,
    required this.catalogs,
    required this.isLoading,
    this.error,
    required this.reload,
    required Widget child,
  }) : super(key: key, child: child);

  static CurtainCatalog of(BuildContext context) {
    final catalog = context.dependOnInheritedWidgetOfExactType<CurtainCatalog>();
    assert(catalog != null, 'CurtainCatalog not found in widget tree');
    return catalog!;
  }

  @override
  bool updateShouldNotify(CurtainCatalog oldWidget) =>
      curtainStyles != oldWidget.curtainStyles ||
      catalogs != oldWidget.catalogs ||
      isLoading != oldWidget.isLoading ||
      error != oldWidget.error;
}
