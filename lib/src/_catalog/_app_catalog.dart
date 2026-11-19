part of '__catalog.dart';

/// Root catalog pairing a canonical registry of [CatalogItem] definitions with a
/// hierarchical tree of [CatalogGroup]s referencing those items by [CatalogItem.itemKey].
class AppCatalog {
  /// Schema version for forward-compatible JSON serialization.
  final int version;

  /// Deduplicated canonical definitions of all [CatalogItem]s in this catalog.
  /// Duplicate `itemKey` or `routeKey` entries are omitted and recorded in
  /// [warningInfo] rather than throwing a blocking error.
  final List<CatalogItem> items;

  /// Top-level groups organizing sub-groups and [CatalogItem.itemKey] references.
  final List<CatalogGroup> groups;

  /// Optional standalone [CatalogItem.itemKey]s displayed directly at the root level
  /// (for example, `'core.dashboard'`).
  final List<String> rootItemKeys;

  /// Non-fatal warnings collected during catalog construction (e.g., duplicate
  /// `itemKey` or `routeKey`), or `null` when the catalog has no warnings.
  final CatalogWarningInfo? warningInfo;

  /// Fast lookup index from [CatalogItem.itemKey] to [CatalogItem].
  final Map<String, CatalogItem> _itemsByKey;

  /// Fast lookup index from normalized [CatalogItem.routeKey] to [CatalogItem].
  final Map<String, CatalogItem> _itemsByRouteKey;

  factory AppCatalog({
    int version = 1,
    required List<CatalogItem> items,
    List<CatalogGroup> groups = const [],
    List<String> rootItemKeys = const [],
  }) {
    final _CatalogDeduplicationResult deduplicated = _deduplicateItems(items);
    final Map<String, CatalogItem> byKey = <String, CatalogItem>{
      for (final CatalogItem item in deduplicated.uniqueItems)
        item.itemKey: item,
    };
    final Map<String, CatalogItem> byRoute = <String, CatalogItem>{
      for (final CatalogItem item in deduplicated.uniqueItems)
        _normalizeRouteKey(item.routeKey): item,
    };

    return AppCatalog._internal(
      version: version,
      items: List<CatalogItem>.unmodifiable(deduplicated.uniqueItems),
      groups: groups,
      rootItemKeys: rootItemKeys,
      warningInfo: deduplicated.warningInfo,
      itemsByKey: Map<String, CatalogItem>.unmodifiable(byKey),
      itemsByRouteKey: Map<String, CatalogItem>.unmodifiable(byRoute),
    );
  }

  AppCatalog._internal({
    required this.version,
    required this.items,
    required this.groups,
    required this.rootItemKeys,
    required this.warningInfo,
    required Map<String, CatalogItem> itemsByKey,
    required Map<String, CatalogItem> itemsByRouteKey,
  })
      : _itemsByKey = itemsByKey,
        _itemsByRouteKey = itemsByRouteKey;

  /// Creates an empty catalog for newly scaffolded applications.
  AppCatalog.empty({this.version = 1})
      : items = const [],
        groups = const [],
        rootItemKeys = const [],
        warningInfo = null,
        _itemsByKey = const {},
        _itemsByRouteKey = const {};

  static _CatalogDeduplicationResult _deduplicateItems(
      List<CatalogItem> sourceItems,) {
    final Map<String, CatalogItem> seenByKey = <String, CatalogItem>{};
    final Map<String, CatalogItem> seenByRoute = <String, CatalogItem>{};
    final List<CatalogItem> uniqueItems = <CatalogItem>[];
    final List<String> conflictDetails = <String>[];

    for (final CatalogItem item in sourceItems) {
      final String normalizedRoute = _normalizeRouteKey(item.routeKey);
      final CatalogItem? existingByKey = seenByKey[item.itemKey];
      final CatalogItem? existingByRoute =
      normalizedRoute.isNotEmpty ? seenByRoute[normalizedRoute] : null;

      if (existingByKey != null) {
        // Keep the first occurrence and skip the duplicate itemKey so startup continues.
        conflictDetails.add(
          'Skipped duplicate itemKey "${item.itemKey}" '
              '(route "${item
              .routeKey}"); kept existing item with route "${existingByKey
              .routeKey}".',
        );
        continue;
      }

      if (existingByRoute != null) {
        // Keep the first occurrence and skip conflicting routeKey entries.
        conflictDetails.add(
          'Skipped duplicate routeKey "${item.routeKey}" on itemKey "${item
              .itemKey}"; '
              'already bound to "${existingByRoute.itemKey}".',
        );
        continue;
      }

      seenByKey[item.itemKey] = item;
      if (normalizedRoute.isNotEmpty) {
        seenByRoute[normalizedRoute] = item;
      }
      uniqueItems.add(item);
    }

    if (conflictDetails.isEmpty) {
      return _CatalogDeduplicationResult(
        uniqueItems: uniqueItems,
        warningInfo: null,
      );
    }

    return _CatalogDeduplicationResult(
      uniqueItems: uniqueItems,
      warningInfo: CatalogWarningInfo(
        message:
        'AppCatalog had ${conflictDetails
            .length} duplicate entry/entries skipped. '
            'Check catalog configuration and fix duplicate itemKey or routeKey values.',
        details: conflictDetails,
      ),
    );
  }

  static String _normalizeRouteKey(String rawPath) {
    if (rawPath.isEmpty) return '';
    final String parsed = Uri
        .parse(rawPath)
        .path;
    if (parsed.length > 1 && parsed.endsWith('/')) {
      return parsed.substring(0, parsed.length - 1);
    }
    return parsed;
  }

  /// Read-only map of [CatalogItem.itemKey] -> [CatalogItem].
  Map<String, CatalogItem> get itemsByKey => _itemsByKey;

  /// Resolves a single [itemKey] to its canonical [CatalogItem], or `null` if missing.
  CatalogItem? findByItemKey(String itemKey) => _itemsByKey[itemKey];

  /// Finds the [CatalogItem] matching the given [routeKey]
  /// (corresponding to [FaRoute.path]), or returns `null` if not found.
  CatalogItem? findByRouteKey(String routeKey) {
    final String normalized = _normalizeRouteKey(routeKey);
    return _itemsByRouteKey[normalized];
  }

  /// Resolves a list of [itemKeys] into concrete [CatalogItem]s, silently skipping
  /// unknown keys while preserving order.
  List<CatalogItem> resolveItems(Iterable<String> itemKeys) {
    final List<CatalogItem> resolved = [];
    for (final String key in itemKeys) {
      final CatalogItem? item = _itemsByKey[key];
      if (item != null) {
        resolved.add(item);
      }
    }
    return resolved;
  }

  /// Resolves standalone root [CatalogItem]s from [rootItemKeys].
  List<CatalogItem> get rootItems => resolveItems(rootItemKeys);

  /// Returns all unique [CatalogItem]s that are actually referenced in the
  /// catalog hierarchy ([rootItemKeys] and [groups]) in traversal order.
  ///
  /// Falls back to [items] when neither [groups] nor [rootItemKeys] are defined.
  List<CatalogItem> get referencedItems {
    if (groups.isEmpty && rootItemKeys.isEmpty) {
      return items;
    }
    final Set<String> seenKeys = {};
    final List<CatalogItem> result = [];

    void addKey(String key) {
      if (!seenKeys.add(key)) return;
      final CatalogItem? item = _itemsByKey[key];
      if (item != null) {
        result.add(item);
      }
    }

    void visitGroup(CatalogGroup group) {
      for (final CatalogGroup subGroup in group.groups) {
        visitGroup(subGroup);
      }
      for (final String key in group.itemKeys) {
        addKey(key);
      }
    }

    for (final CatalogGroup group in groups) {
      visitGroup(group);
    }
    for (final String key in rootItemKeys) {
      addKey(key);
    }
    return result;
  }

  /// Returns a filtered copy of this catalog containing only [CatalogItem]s
  /// whose [CatalogItem.itemKey] is in [allowedItemKeys], and pruning any
  /// [CatalogGroup] branches that end up with zero valid items.
  AppCatalog filterByPermittedItemKeys(Set<String> allowedItemKeys) {
    final List<CatalogItem> filteredItems =
    items
        .where((CatalogItem item) => allowedItemKeys.contains(item.itemKey))
        .toList();
    final Set<String> validKeys = {
      for (final CatalogItem item in filteredItems) item.itemKey,
    };

    List<CatalogGroup> filterGroups(List<CatalogGroup> sourceGroups) {
      final List<CatalogGroup> result = [];
      for (final CatalogGroup group in sourceGroups) {
        final List<CatalogGroup> filteredSubGroups = filterGroups(group.groups);
        final List<String> filteredItemKeys =
        group.itemKeys.where(validKeys.contains).toList();
        if (filteredSubGroups.isNotEmpty || filteredItemKeys.isNotEmpty) {
          result.add(
            group.copyWith(
              groups: filteredSubGroups,
              itemKeys: filteredItemKeys,
            ),
          );
        }
      }
      return result;
    }

    return AppCatalog(
      version: version,
      items: filteredItems,
      groups: filterGroups(groups),
      rootItemKeys: rootItemKeys.where(validKeys.contains).toList(),
    );
  }

  /// Searches across all unique referenced [CatalogItem]s by title, subtitle,
  /// description, itemKey, routeKey, moduleName, or keywords.
  List<CatalogItem> search(String query) {
    final String normalized = query.trim().toLowerCase();
    final List<CatalogItem> pool = referencedItems;
    if (normalized.isEmpty) {
      return pool;
    }
    return pool.where((item) => item.matchesQuery(normalized)).toList();
  }

  /// Searches across the group hierarchy and returns each matching [CatalogItem]
  /// paired with its ancestor [CatalogGroup] path.
  List<CatalogSearchMatch> searchWithPath(String query) {
    final String normalized = query.trim().toLowerCase();
    final List<CatalogSearchMatch> results = [];

    void traverseGroup(CatalogGroup group, List<CatalogGroup> path) {
      final List<CatalogGroup> nextPath = [...path, group];
      for (final CatalogGroup subGroup in group.groups) {
        traverseGroup(subGroup, nextPath);
      }
      for (final String key in group.itemKeys) {
        final CatalogItem? item = _itemsByKey[key];
        if (item != null &&
            (normalized.isEmpty || item.matchesQuery(normalized))) {
          results.add(CatalogSearchMatch(item: item, groupPath: nextPath));
        }
      }
    }

    for (final String key in rootItemKeys) {
      final CatalogItem? item = _itemsByKey[key];
      if (item != null &&
          (normalized.isEmpty || item.matchesQuery(normalized))) {
        results.add(CatalogSearchMatch(item: item, groupPath: const []));
      }
    }
    for (final CatalogGroup group in groups) {
      traverseGroup(group, const []);
    }
    return results;
  }

  /// Validates that all [CatalogGroup.itemKeys] and [rootItemKeys] exist in [items],
  /// returning a list of missing `itemKey` references (empty when valid).
  List<String> findUnresolvedItemKeys() {
    final List<String> missing = [];
    void checkKeys(Iterable<String> keys) {
      for (final String key in keys) {
        if (!_itemsByKey.containsKey(key) && !missing.contains(key)) {
          missing.add(key);
        }
      }
    }

    void visitGroup(CatalogGroup group) {
      checkKeys(group.itemKeys);
      for (final CatalogGroup subGroup in group.groups) {
        visitGroup(subGroup);
      }
    }

    checkKeys(rootItemKeys);
    for (final CatalogGroup group in groups) {
      visitGroup(group);
    }
    return missing;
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
}

class _CatalogDeduplicationResult {
  final List<CatalogItem> uniqueItems;
  final CatalogWarningInfo? warningInfo;

  const _CatalogDeduplicationResult({
    required this.uniqueItems,
    required this.warningInfo,
  });
}
