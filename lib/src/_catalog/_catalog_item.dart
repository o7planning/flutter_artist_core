part of '__catalog.dart';

/// Canonical definition of a navigable screen destination inside [AppCatalog].
///
/// Each [CatalogItem] is defined once in [AppCatalog.items] and referenced by
/// one or more [CatalogGroup]s via its stable [itemKey].
final class CatalogItem {
  /// Stable logical identifier for this catalog item (e.g., `'hr.employee'`,
  /// `'inventory.product'`). Used for group references, permissions, workspace
  /// pinning/recents, and audit keys independently of URL/route changes.
  final String itemKey;

  /// Display label shown in Launchpad tiles and TreeView rows.
  final String title;

  /// Route key matching [FaRoute.path] in [FlutterArtistRouter].
  final String routeKey;

  /// Optional secondary description or module code.
  final String? subtitle;

  /// Optional detailed description of what this catalog item covers.
  final String? description;

  /// Logical icon identifier resolved by the UI layer (kept as a String
  /// so the catalog remains cleanly serializable to JSON).
  final String? iconKey;

  /// Optional technical name of the primary [FeatureModule] hosted by this route.
  final String? moduleName;

  /// Additional search aliases (e.g., ASCII unaccented text, module codes).
  final List<String> keywords;

  /// Optional short badge text (e.g., `'NEW'`, `'BETA'`, or code `'48b'`).
  final String? badge;

  const CatalogItem({
    required this.itemKey,
    required this.title,
    required this.routeKey,
    this.subtitle,
    this.description,
    this.iconKey,
    this.moduleName,
    this.keywords = const [],
    this.badge,
  });

  /// Checks whether this item matches a normalized lowercase search [query].
  bool matchesQuery(String normalizedQuery) {
    if (title.toLowerCase().contains(normalizedQuery)) return true;
    if (itemKey.toLowerCase().contains(normalizedQuery)) return true;
    if (routeKey.toLowerCase().contains(normalizedQuery)) return true;
    if (subtitle != null && subtitle!.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    if (moduleName != null &&
        moduleName!.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    if (description != null &&
        description!.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    if (badge != null && badge!.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    for (final String kw in keywords) {
      if (kw.toLowerCase().contains(normalizedQuery)) return true;
    }
    return false;
  }

  CatalogItem copyWith({
    String? itemKey,
    String? title,
    String? routeKey,
    String? subtitle,
    String? description,
    String? iconKey,
    String? moduleName,
    List<String>? keywords,
    String? badge,
  }) {
    return CatalogItem(
      itemKey: itemKey ?? this.itemKey,
      title: title ?? this.title,
      routeKey: routeKey ?? this.routeKey,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      moduleName: moduleName ?? this.moduleName,
      keywords: keywords ?? this.keywords,
      badge: badge ?? this.badge,
    );
  }

  Map<String, dynamic> toJson() {
    return AppCatalogJsonParser.itemToJson(this);
  }
}
