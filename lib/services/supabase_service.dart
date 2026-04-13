import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String _supabaseStorageBucketPath =
    '/storage/v1/object/public/curtain-images/';
final Set<String> _imageResolutionDebugMessages = <String>{};

Map<String, String> _parseLocalizedText(dynamic value) {
  if (value is Map) {
    return value.map(
      (key, entryValue) => MapEntry(
        key.toString(),
        entryValue?.toString() ?? '',
      ),
    );
  }

  if (value is String) {
    return {'en': value};
  }

  return <String, String>{};
}

String _resolveLocalizedText(
  Map<String, String> values,
  String langCode, {
  required String fallback,
}) {
  final normalized = values.map(
    (key, value) => MapEntry(key, value.trim()),
  )..removeWhere((key, value) => value.isEmpty);

  if (normalized.isEmpty) return fallback;

  return normalized[langCode] ??
      normalized['en'] ??
      normalized['uz'] ??
      normalized['ru'] ??
      normalized.values.first;
}

String _normalizeStoragePath(String? path) {
  return path?.trim() ?? '';
}

bool _isAbsoluteUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null && uri.hasScheme && uri.host.isNotEmpty;
}

bool _isSupabaseStorageUrl(String value) {
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    return false;
  }

  return uri.host.endsWith('.supabase.co') &&
      uri.path.toLowerCase().contains(_supabaseStorageBucketPath);
}

String _getConfiguredImageBaseUrl() {
  if (!dotenv.isInitialized) return '';
  return dotenv.maybeGet('IMAGE_CDN_BASE_URL', fallback: '')?.trim() ?? '';
}

void _debugImageResolutionOnce(String message) {
  if (!_imageResolutionDebugMessages.add(message)) return;
  debugPrint(message);
}

String _resolveExternalImageUrl(String path) {
  final configuredBaseUrl = _getConfiguredImageBaseUrl();
  if (configuredBaseUrl.isEmpty) return '';

  final baseUri = Uri.tryParse(configuredBaseUrl);
  if (baseUri == null || !baseUri.hasScheme || baseUri.host.isEmpty) {
    return '';
  }

  return baseUri.resolve(path).toString();
}

String _rewriteSupabaseStorageUrlToExternalBase(String imageUrl) {
  if (!_isSupabaseStorageUrl(imageUrl)) return '';

  final configuredBaseUrl = _getConfiguredImageBaseUrl();
  if (configuredBaseUrl.isEmpty) return '';

  final imageUri = Uri.tryParse(imageUrl);
  final baseUri = Uri.tryParse(configuredBaseUrl);
  if (imageUri == null ||
      baseUri == null ||
      !baseUri.hasScheme ||
      baseUri.host.isEmpty) {
    return '';
  }

  final normalizedPath = imageUri.path.toLowerCase();
  final bucketIndex = normalizedPath.indexOf(_supabaseStorageBucketPath);
  if (bucketIndex == -1) return '';

  final storagePath = imageUri.path.substring(
    bucketIndex + _supabaseStorageBucketPath.length,
  );
  if (storagePath.isEmpty) return '';

  return baseUri.resolve(Uri.decodeComponent(storagePath)).toString();
}

String _getStoragePublicUrl(String path) {
  final normalizedPath = path.trim();
  if (normalizedPath.isEmpty) return '';

  final migratedExternalUrl =
      _rewriteSupabaseStorageUrlToExternalBase(normalizedPath);
  if (migratedExternalUrl.isNotEmpty) {
    _debugImageResolutionOnce(
      'Rewriting Supabase Storage image URL to IMAGE_CDN_BASE_URL: $normalizedPath',
    );
    return migratedExternalUrl;
  }

  if (_isAbsoluteUrl(normalizedPath)) {
    if (_isSupabaseStorageUrl(normalizedPath)) {
      _debugImageResolutionOnce(
        'Blocked Supabase Storage image URL because IMAGE_CDN_BASE_URL could not rewrite it: $normalizedPath',
      );
      return '';
    }

    return normalizedPath;
  }

  final externalImageUrl = _resolveExternalImageUrl(normalizedPath);
  if (externalImageUrl.isNotEmpty) {
    return externalImageUrl;
  }

  _debugImageResolutionOnce(
    'Blocked Supabase Storage fallback for image path because IMAGE_CDN_BASE_URL is unavailable: $normalizedPath',
  );
  return '';
}

/// Catalog Model - Multi-language support
class Catalog {
  final int id;
  final Map<String, String> names; // e.g., {'en': 'Classic', 'ru': 'Классика'}
  final int sortOrder;

  Catalog({
    required this.id,
    required this.names,
    this.sortOrder = 0,
  });

  /// Get name in specific language, fallback to English
  String getName(String langCode) {
    return names[langCode] ?? names['en'] ?? 'Catalog';
  }

  factory Catalog.fromJson(Map<String, dynamic> json) {
    return Catalog(
      id: json['id'] as int,
      names: Map<String, String>.from(json['name'] ?? {}),
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}

/// CurtainStyle Model - Matches new schema linked to Catalog
class CurtainStyle {
  final String id;
  final int catalogId; // Replaces 'category' string
  final Map<String, String> names;
  final Map<String, String> descriptions;
  final String imagePath;
  final String thumbnailPath;
  final double priceUSD;
  final int sortOrder;

  CurtainStyle({
    required this.id,
    required this.catalogId,
    required this.names,
    required this.descriptions,
    required this.imagePath,
    required this.thumbnailPath,
    required this.priceUSD,
    this.sortOrder = 0,
  });

  String getName(String langCode) {
    return _resolveLocalizedText(
      names,
      langCode,
      fallback: 'Unnamed Curtain',
    );
  }

  String getDescription(String langCode) {
    return _resolveLocalizedText(
      descriptions,
      langCode,
      fallback: '',
    );
  }

  String get effectiveThumbnailPath {
    return thumbnailPath.isEmpty ? imagePath : thumbnailPath;
  }

  /// Get the preferred public image URL, favoring the external CDN.
  String get imageUrl {
    return _getStoragePublicUrl(imagePath);
  }

  /// Smaller image for list/grid surfaces. Falls back to the full image.
  String get thumbnailUrl {
    return _getStoragePublicUrl(effectiveThumbnailPath);
  }

  factory CurtainStyle.fromJson(Map<String, dynamic> json) {
    return CurtainStyle(
      id: (json['id'] ?? '').toString(),
      catalogId: json['catalog_id'] as int? ?? 0,
      names: _parseLocalizedText(json['name']),
      descriptions: _parseLocalizedText(json['description']),
      imagePath: _normalizeStoragePath(json['image_path'] as String?),
      thumbnailPath: _normalizeStoragePath(json['thumbnail_path'] as String?),
      priceUSD: (json['price_usd'] as num?)?.toDouble() ?? 0.0,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}

/// Curtain Service
class CurtainService {
  static final SupabaseClient _client = Supabase.instance.client;
  static const int defaultCurtainPageSize = 12;
  static const Duration _retryDelay = Duration(milliseconds: 500);
  static const String _catalogSelectColumns = 'id,name,sort_order';
  static const String _curtainStyleSelectColumns =
      'id,catalog_id,name,description,image_path,thumbnail_path,price_usd,sort_order';
  static const String _legacyCurtainStyleSelectColumns =
      'id,catalog_id,name,description,image_path,price_usd,sort_order';
  static bool? _supportsThumbnailPathColumn;
  static bool _didLogMissingThumbnailPathColumn = false;

  /// Fetch all catalogs, ordered by sort_order
  /// Retries once on failure
  static Future<List<Catalog>> getCatalogs() async {
    int attempts = 0;
    while (attempts < 2) {
      try {
        final response = await _client
            .from('catalogs')
            .select(_catalogSelectColumns)
            .order('sort_order');

        return (response as List)
            .map((json) => Catalog.fromJson(json as Map<String, dynamic>))
            .toList();
      } catch (e) {
        attempts++;
        debugPrint('Error fetching catalogs (Attempt $attempts): $e');
        if (attempts >= 2) return [];
        await Future.delayed(_retryDelay);
      }
    }
    return [];
  }

  /// Fetch a page of active curtain styles
  /// Retries once on failure
  static Future<List<CurtainStyle>> getCurtainStylesPage({
    int offset = 0,
    int limit = defaultCurtainPageSize,
  }) async {
    int attempts = 0;
    while (attempts < 2) {
      try {
        return await _fetchCurtainStylesPageWithFallback(
          offset: offset,
          limit: limit,
        );
      } catch (e) {
        attempts++;
        debugPrint('Error fetching curtain styles (Attempt $attempts): $e');
        if (attempts >= 2) return [];
        await Future.delayed(_retryDelay);
      }
    }
    return [];
  }

  static Future<List<CurtainStyle>> _fetchCurtainStylesPageWithFallback({
    required int offset,
    required int limit,
  }) async {
    if (_supportsThumbnailPathColumn == false) {
      return _fetchCurtainStylesPage(
        offset: offset,
        limit: limit,
        selectColumns: _legacyCurtainStyleSelectColumns,
      );
    }

    try {
      final styles = await _fetchCurtainStylesPage(
        offset: offset,
        limit: limit,
        selectColumns: _curtainStyleSelectColumns,
      );

      _supportsThumbnailPathColumn = true;
      return styles;
    } on PostgrestException catch (e) {
      if (!_isMissingThumbnailPathColumnError(e)) rethrow;

      _supportsThumbnailPathColumn = false;
      if (!_didLogMissingThumbnailPathColumn) {
        _didLogMissingThumbnailPathColumn = true;
        debugPrint(
          'Supabase column curtain_styles.thumbnail_path is missing; using legacy curtain query until the migration is run.',
        );
      }

      return _fetchCurtainStylesPage(
        offset: offset,
        limit: limit,
        selectColumns: _legacyCurtainStyleSelectColumns,
      );
    }
  }

  static Future<List<CurtainStyle>> _fetchCurtainStylesPage({
    required int offset,
    required int limit,
    required String selectColumns,
  }) async {
    final response = await _client
        .from('curtain_styles')
        .select(selectColumns)
        .order('sort_order')
        .range(offset, offset + limit - 1);

    return (response as List)
        .map((json) => CurtainStyle.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  static bool isInitialized() {
    try {
      return Supabase.instance.client.rest.headers.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static bool _isMissingThumbnailPathColumnError(PostgrestException error) {
    final details = error.details?.toString() ?? '';
    return error.code == '42703' &&
        (error.message.contains('thumbnail_path') ||
            details.contains('thumbnail_path'));
  }
}
