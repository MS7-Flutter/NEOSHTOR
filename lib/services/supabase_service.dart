import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
  final String name;
  final String description;
  final String imagePath;
  final double priceUSD;
  final int sortOrder;

  CurtainStyle({
    required this.id,
    required this.catalogId,
    required this.name,
    required this.description,
    required this.imagePath,
    required this.priceUSD,
    this.sortOrder = 0,
  });

  /// Get full Supabase Storage URL for image
  String get imageUrl {
    final supabase = Supabase.instance.client;
    return supabase.storage
        .from('curtain-images')
        .getPublicUrl(imagePath);
  }

  factory CurtainStyle.fromJson(Map<String, dynamic> json) {
    return CurtainStyle(
      id: (json['id'] ?? '').toString(),
      catalogId: json['catalog_id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unnamed Curtain',
      description: json['description'] as String? ?? '',
      imagePath: json['image_path'] as String? ?? '',
      priceUSD: (json['price_usd'] as num?)?.toDouble() ?? 0.0,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}

/// Curtain Service
class CurtainService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Fetch all catalogs, ordered by sort_order
  /// Retries once on failure
  static Future<List<Catalog>> getCatalogs() async {
    int attempts = 0;
    while (attempts < 2) {
      try {
        final response = await _client
            .from('catalogs')
            .select()
            .order('sort_order');
        
        return (response as List)
            .map((json) => Catalog.fromJson(json as Map<String, dynamic>))
            .toList();
      } catch (e) {
        attempts++;
        debugPrint('Error fetching catalogs (Attempt $attempts): $e');
        if (attempts >= 2) return [];
        await Future.delayed(const Duration(milliseconds: 500)); // Wait before retry
      }
    }
    return [];
  }

  /// Fetch all active curtain styles
  /// Retries once on failure
  static Future<List<CurtainStyle>> getCurtainStyles() async {
    int attempts = 0;
    while (attempts < 2) {
      try {
        final response = await _client
            .from('curtain_styles')
            .select()
            .order('sort_order');

        return (response as List)
            .map((json) => CurtainStyle.fromJson(json as Map<String, dynamic>))
            .toList();
      } catch (e) {
        attempts++;
        debugPrint('Error fetching curtain styles (Attempt $attempts): $e');
        if (attempts >= 2) return [];
        await Future.delayed(const Duration(milliseconds: 500)); // Wait before retry
      }
    }
    return [];
  }

  static bool isInitialized() {
    try {
      return Supabase.instance.client.rest.headers.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
