part of '__catalog.dart';

/// A leaf entry representing a navigable screen destination.
final class CatalogItem extends CatalogEntry {
  /// Route key matching [FaRoute.path] in [FlutterArtistRouter].
  final String routeKey;

  /// Optional technical name of the primary [FeatureModule] hosted by this route.
  final String? moduleName;

  /// Additional search aliases (e.g., ASCII unaccented text, module codes).
  final List<String> keywords;

  /// Optional short badge text (e.g., `'NEW'`, `'BETA'`, or code `'48b'`).
  final String? badge;

  /// Whether this item is pinned by default in quick-access views.
  final bool pinned;

  const CatalogItem({
    required super.id,
    required super.title,
    required this.routeKey,
    super.subtitle,
    super.iconKey,
    this.moduleName,
    this.keywords = const [],
    this.badge,
    this.pinned = false,
  });

  /// Checks whether this item matches a normalized lowercase search [query].
  bool matchesQuery(String normalizedQuery) {
    if (title.toLowerCase().contains(normalizedQuery)) return true;
    if (routeKey.toLowerCase().contains(normalizedQuery)) return true;
    if (subtitle != null && subtitle!.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    if (moduleName != null &&
        moduleName!.toLowerCase().contains(normalizedQuery)) {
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
    String? id,
    String? title,
    String? routeKey,
    String? subtitle,
    String? iconKey,
    String? moduleName,
    List<String>? keywords,
    String? badge,
    bool? pinned,
  }) {
    return CatalogItem(
      id: id ?? this.id,
      title: title ?? this.title,
      routeKey: routeKey ?? this.routeKey,
      subtitle: subtitle ?? this.subtitle,
      iconKey: iconKey ?? this.iconKey,
      moduleName: moduleName ?? this.moduleName,
      keywords: keywords ?? this.keywords,
      badge: badge ?? this.badge,
      pinned: pinned ?? this.pinned,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return AppCatalogJsonParser.itemToJson(this);
  }
}
