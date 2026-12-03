part of '__catalog.dart';

/// Search hit pairing a matched [CatalogItem] with its ancestor [CatalogGroup] trail.
class CatalogSearchMatch {
  final CatalogItem item;
  final List<CatalogGroup> groupPath;

  const CatalogSearchMatch({
    required this.item,
    required this.groupPath,
  });

  /// Top-level subsystem group (e.g., HR, Sales, Inventory), if any.
  CatalogGroup? get subsystem => groupPath.isNotEmpty ? groupPath.first : null;

  /// Human-readable breadcrumb path such as `"Inventory > Reports"`.
  String get pathLabel => groupPath.map((g) => g.title).join(' › ');
}
