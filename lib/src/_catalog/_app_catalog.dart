part of '__catalog.dart';

/// Root catalog representing the hierarchical navigation structure of groups
/// and navigable screen entries for both Launchpad overlays and TreeView shells.
class AppCatalog {
  /// Schema version for forward-compatible JSON serialization.
  final int version;

  /// Top-level entries (groups and standalone catalog items).
  final List<CatalogEntry> entries;

  const AppCatalog({this.version = 1, required this.entries});

  /// Creates an empty catalog.
  const AppCatalog.empty({this.version = 1}) : entries = const [];

  /// Returns a new [AppCatalog] where all [CatalogGroup]s are placed before
  /// [CatalogItem]s at every hierarchy level, preserving relative order.
  AppCatalog withGroupsFirst() {
    return AppCatalog(version: version, entries: _sortGroupsFirst(entries));
  }

  /// Flattens and returns all [CatalogItem]s across the entire tree.
  List<CatalogItem> get allItems {
    final List<CatalogItem> result = [];
    void collect(List<CatalogEntry> currentEntries) {
      for (final CatalogEntry entry in currentEntries) {
        switch (entry) {
          case CatalogGroup(:final children):
            collect(children);
          case CatalogItem():
            result.add(entry);
        }
      }
    }

    collect(entries);
    return result;
  }

  /// Searches across all nested groups and returns each matching [CatalogItem]
  /// together with its ancestor [CatalogGroup] hierarchy.
  List<CatalogSearchMatch> searchWithPath(String query) {
    final String normalized = query.trim().toLowerCase();
    final List<CatalogSearchMatch> results = [];

    void traverse(List<CatalogEntry> currentEntries, List<CatalogGroup> path) {
      for (final CatalogEntry entry in currentEntries) {
        switch (entry) {
          case CatalogGroup():
            traverse(entry.children, [...path, entry]);
          case CatalogItem():
            if (normalized.isEmpty || entry.matchesQuery(normalized)) {
              results.add(CatalogSearchMatch(item: entry, groupPath: path));
            }
        }
      }
    }

    traverse(entries, const []);
    return results;
  }

  /// Searches across all nested groups and returns matching [CatalogItem]s
  /// by title, subtitle, itemKey, routeKey, moduleName, or keywords.
  List<CatalogItem> search(String query) {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return allItems;
    }
    return allItems.where((item) => item.matchesQuery(normalized)).toList();
  }

  /// Finds the first [CatalogItem] matching the given stable [itemKey],
  /// or returns `null` if not found.
  CatalogItem? findByItemKey(String itemKey) {
    for (final CatalogItem item in allItems) {
      if (item.itemKey == itemKey) {
        return item;
      }
    }
    return null;
  }

  /// Finds the first [CatalogItem] matching the given [routeKey]
  /// (corresponding to [FaRoute.path]), or returns `null` if not found.
  CatalogItem? findByRouteKey(String routeKey) {
    for (final CatalogItem item in allItems) {
      if (item.routeKey == routeKey) {
        return item;
      }
    }
    return null;
  }

  /// Serializes this catalog to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return AppCatalogJsonParser.toJson(this);
  }

  /// Serializes this catalog to a formatted or compact JSON string.
  String toJsonString({bool pretty = false}) {
    final Map<String, dynamic> map = toJson();
    if (pretty) {
      return const JsonEncoder.withIndent('  ').convert(map);
    }
    return jsonEncode(map);
  }

  /// Deserializes an [AppCatalog] from a JSON map.
  factory AppCatalog.fromJson(Map<String, dynamic> json) {
    return AppCatalogJsonParser.fromJson(json);
  }

  /// Deserializes an [AppCatalog] from a raw JSON string.
  factory AppCatalog.fromJsonString(String source) {
    return AppCatalogJsonParser.fromJsonString(source);
  }

  static List<CatalogEntry> _sortGroupsFirst(List<CatalogEntry> source) {
    final List<CatalogGroup> groups = [];
    final List<CatalogItem> items = [];

    for (final CatalogEntry entry in source) {
      switch (entry) {
        case CatalogGroup():
          groups.add(entry.withGroupsFirst());
        case CatalogItem():
          items.add(entry);
      }
    }
    return [...groups, ...items];
  }
}
