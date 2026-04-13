import 'package:flutter/material.dart';

import '../../services/supabase_service.dart';

// Curtain Catalog Provider - Manages curtain styles and catalogs from Supabase
class CurtainCatalogController extends ChangeNotifier {
  static const int _curtainPageSize = CurtainService.defaultCurtainPageSize;

  List<CurtainStyle> _curtainStyles = const [];
  List<Catalog> _catalogs = const [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _nextCurtainOffset = 0;
  String? _error;
  bool _didRequestInitialLoad = false;
  bool _isDisposed = false;

  List<CurtainStyle> get curtainStyles => _curtainStyles;
  List<Catalog> get catalogs => _catalogs;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;

  Future<void> ensureLoaded() async {
    if (_didRequestInitialLoad) return;
    _didRequestInitialLoad = true;
    await reload();
  }

  Future<void> reload() async {
    if (_isLoading || _isLoadingMore) return;

    _isLoading = true;
    _error = null;
    _notifyListenersSafely();

    try {
      final results = await Future.wait([
        CurtainService.getCurtainStylesPage(limit: _curtainPageSize),
        CurtainService.getCatalogs(),
      ]);

      final styles = (results[0] as List<CurtainStyle>).toList(growable: false);
      final catalogs = (results[1] as List<Catalog>).toList(growable: false);

      _curtainStyles = styles;
      _catalogs = catalogs;
      _nextCurtainOffset = styles.length;
      _hasMore = styles.length == _curtainPageSize;
      _isLoadingMore = false;
    } catch (e) {
      _error = e.toString();
      _isLoadingMore = false;
    } finally {
      _isLoading = false;
      _notifyListenersSafely();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) {
      return;
    }

    _isLoadingMore = true;
    _error = null;
    _notifyListenersSafely();

    try {
      final nextStyles = await CurtainService.getCurtainStylesPage(
        offset: _nextCurtainOffset,
        limit: _curtainPageSize,
      );

      final existingIds = _curtainStyles.map((style) => style.id).toSet();
      final uniqueStyles = nextStyles
          .where((style) => existingIds.add(style.id))
          .toList(growable: false);

      _curtainStyles = [..._curtainStyles, ...uniqueStyles];
      _nextCurtainOffset += nextStyles.length;
      _hasMore = nextStyles.length == _curtainPageSize;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      _notifyListenersSafely();
    }
  }

  void _notifyListenersSafely() {
    if (_isDisposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

class CurtainCatalogScope extends StatefulWidget {
  final Widget child;

  const CurtainCatalogScope({
    super.key,
    required this.child,
  });

  @override
  State<CurtainCatalogScope> createState() => _CurtainCatalogScopeState();
}

class _CurtainCatalogScopeState extends State<CurtainCatalogScope> {
  late final CurtainCatalogController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CurtainCatalogController();
    _controller.ensureLoaded();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CurtainCatalog(
      controller: _controller,
      child: widget.child,
    );
  }
}

class CurtainCatalog extends InheritedNotifier<CurtainCatalogController> {
  const CurtainCatalog({
    super.key,
    required CurtainCatalogController controller,
    required Widget child,
  }) : super(
          notifier: controller,
          child: child,
        );

  static CurtainCatalogController of(BuildContext context) {
    final catalog =
        context.dependOnInheritedWidgetOfExactType<CurtainCatalog>();
    assert(catalog != null, 'CurtainCatalog not found in widget tree');
    return catalog!.notifier!;
  }
}
