part of '__catalog.dart';

/// Bidirectional JSON serializer and deserializer for [AppCatalog] hierarchies.
class AppCatalogJsonParser {
  static const String typeKey = 'type';
  static const String typeGroup = 'group';
  static const String typeItem = 'item';

  const AppCatalogJsonParser._();

  /// Parses a raw JSON string into an [AppCatalog].
  ///
  /// Accepts either a JSON object (`{"version": 1, "entries": [...]}`)
  /// or a top-level JSON array (`[...]`).
  static AppCatalog fromJsonString(String source) {
    final dynamic decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return fromJson(decoded);
    }
    if (decoded is List<dynamic>) {
      return AppCatalog(
        version: 1,
        entries: _parseEntryList(decoded, path: r'$'),
      );
    }
    throw FormatException(
      'Expected a JSON object or array at root, but got ${decoded.runtimeType}.',
    );
  }

  /// Parses a JSON map into an [AppCatalog].
  static AppCatalog fromJson(Map<String, dynamic> json) {
    final int version = _readOptionalInt(json, 'version', path: r'$') ?? 1;
    final dynamic rawEntries =
        json['entries'] ?? json['nodes'] ?? json['items'];
    if (rawEntries == null) {
      return AppCatalog(version: version, entries: const []);
    }
    if (rawEntries is! List<dynamic>) {
      throw FormatException(
        'Expected "entries" to be a List, but got ${rawEntries.runtimeType}.',
      );
    }
    return AppCatalog(
      version: version,
      entries: _parseEntryList(rawEntries, path: r'$.entries'),
    );
  }

  /// Serializes an [AppCatalog] into a JSON-compatible map.
  static Map<String, dynamic> toJson(AppCatalog catalog) {
    return <String, dynamic>{
      'version': catalog.version,
      'entries': catalog.entries.map(entryToJson).toList(),
    };
  }

  /// Parses a single [CatalogEntry] from a JSON map.
  static CatalogEntry entryFromJson(
    Map<String, dynamic> json, {
    String path = r'$',
  }) {
    final String rawType = _readRequiredString(json, typeKey, path: path);
    return switch (rawType) {
      typeGroup => groupFromJson(json, path: path),
      typeItem => itemFromJson(json, path: path),
      _ =>
        throw FormatException(
          'Unknown catalog entry type "$rawType" at $path. '
          'Expected "$typeGroup" or "$typeItem".',
        ),
    };
  }

  /// Serializes any [CatalogEntry] into a JSON-compatible map.
  static Map<String, dynamic> entryToJson(CatalogEntry entry) {
    return switch (entry) {
      CatalogGroup() => groupToJson(entry),
      CatalogItem() => itemToJson(entry),
    };
  }

  /// Parses a [CatalogGroup] from a JSON map.
  static CatalogGroup groupFromJson(
    Map<String, dynamic> json, {
    String path = r'$',
  }) {
    final String id = _readRequiredString(json, 'id', path: path);
    final String title = _readRequiredString(json, 'title', path: path);
    final String? subtitle = _readOptionalString(json, 'subtitle', path: path);
    final String? iconKey = _readOptionalString(json, 'iconKey', path: path);
    final bool expandedByDefault =
        _readOptionalBool(json, 'expandedByDefault', path: path) ?? false;

    final dynamic rawChildren = json['children'] ?? const <dynamic>[];
    if (rawChildren is! List<dynamic>) {
      throw FormatException(
        'Expected "children" at $path to be a List, '
        'but got ${rawChildren.runtimeType}.',
      );
    }

    return CatalogGroup(
      id: id,
      title: title,
      subtitle: subtitle,
      iconKey: iconKey,
      expandedByDefault: expandedByDefault,
      children: _parseEntryList(rawChildren, path: '$path.children'),
    );
  }

  /// Serializes a [CatalogGroup] into a JSON-compatible map.
  static Map<String, dynamic> groupToJson(CatalogGroup group) {
    return <String, dynamic>{
      typeKey: typeGroup,
      'id': group.id,
      'title': group.title,
      if (group.subtitle != null) 'subtitle': group.subtitle,
      if (group.iconKey != null) 'iconKey': group.iconKey,
      if (group.expandedByDefault) 'expandedByDefault': true,
      'children': group.children.map(entryToJson).toList(),
    };
  }

  /// Parses a [CatalogItem] from a JSON map.
  static CatalogItem itemFromJson(
    Map<String, dynamic> json, {
    String path = r'$',
  }) {
    final String id = _readRequiredString(json, 'id', path: path);
    final String title = _readRequiredString(json, 'title', path: path);
    final String routeKey = _readRequiredString(json, 'routeKey', path: path);

    // Prefer `itemKey`, accept `catalogItemKey` as a legacy alias, or fall back to `routeKey` if omitted.
    final String? rawItemKey =
        _readOptionalString(json, 'itemKey', path: path) ??
        _readOptionalString(json, 'catalogItemKey', path: path);
    final String itemKey =
        (rawItemKey != null && rawItemKey.trim().isNotEmpty)
            ? rawItemKey
            : routeKey;

    final String? subtitle = _readOptionalString(json, 'subtitle', path: path);
    final String? iconKey = _readOptionalString(json, 'iconKey', path: path);
    final String? moduleName = _readOptionalString(
      json,
      'moduleName',
      path: path,
    );
    final String? badge = _readOptionalString(json, 'badge', path: path);
    final bool pinned = _readOptionalBool(json, 'pinned', path: path) ?? false;
    final List<String> keywords = _readOptionalStringList(
      json,
      'keywords',
      path: path,
    );

    return CatalogItem(
      id: id,
      itemKey: itemKey,
      title: title,
      routeKey: routeKey,
      subtitle: subtitle,
      iconKey: iconKey,
      moduleName: moduleName,
      keywords: keywords,
      badge: badge,
      pinned: pinned,
    );
  }

  /// Serializes a [CatalogItem] into a JSON-compatible map.
  static Map<String, dynamic> itemToJson(CatalogItem item) {
    return <String, dynamic>{
      typeKey: typeItem,
      'id': item.id,
      'itemKey': item.itemKey,
      'title': item.title,
      'routeKey': item.routeKey,
      if (item.subtitle != null) 'subtitle': item.subtitle,
      if (item.iconKey != null) 'iconKey': item.iconKey,
      if (item.moduleName != null) 'moduleName': item.moduleName,
      if (item.keywords.isNotEmpty) 'keywords': item.keywords,
      if (item.badge != null) 'badge': item.badge,
      if (item.pinned) 'pinned': true,
    };
  }

  static List<CatalogEntry> _parseEntryList(
    List<dynamic> list, {
    required String path,
  }) {
    final List<CatalogEntry> result = [];
    for (int i = 0; i < list.length; i++) {
      final dynamic element = list[i];
      final String itemPath = '$path[$i]';
      if (element is! Map<String, dynamic>) {
        throw FormatException(
          'Expected a JSON object at $itemPath, but got ${element.runtimeType}.',
        );
      }
      result.add(entryFromJson(element, path: itemPath));
    }
    return result;
  }

  static String _readRequiredString(
    Map<String, dynamic> json,
    String key, {
    required String path,
  }) {
    final dynamic value = json[key];
    if (value is String && value.trim().isNotEmpty) {
      return value;
    }
    throw FormatException(
      'Missing or invalid non-empty String for "$key" at $path.',
    );
  }

  static String? _readOptionalString(
    Map<String, dynamic> json,
    String key, {
    required String path,
  }) {
    final dynamic value = json[key];
    if (value == null) return null;
    if (value is String) return value;
    throw FormatException(
      'Expected "$key" at $path to be a String, but got ${value.runtimeType}.',
    );
  }

  static int? _readOptionalInt(
    Map<String, dynamic> json,
    String key, {
    required String path,
  }) {
    final dynamic value = json[key];
    if (value == null) return null;
    if (value is int) return value;
    throw FormatException(
      'Expected "$key" at $path to be an int, but got ${value.runtimeType}.',
    );
  }

  static bool? _readOptionalBool(
    Map<String, dynamic> json,
    String key, {
    required String path,
  }) {
    final dynamic value = json[key];
    if (value == null) return null;
    if (value is bool) return value;
    throw FormatException(
      'Expected "$key" at $path to be a bool, but got ${value.runtimeType}.',
    );
  }

  static List<String> _readOptionalStringList(
    Map<String, dynamic> json,
    String key, {
    required String path,
  }) {
    final dynamic value = json[key];
    if (value == null) return const [];
    if (value is! List<dynamic>) {
      throw FormatException(
        'Expected "$key" at $path to be a List<String>, '
        'but got ${value.runtimeType}.',
      );
    }
    return value.map((dynamic e) {
      if (e is String) return e;
      throw FormatException(
        'Expected all elements of "$key" at $path to be Strings, '
        'but got ${e.runtimeType}.',
      );
    }).toList();
  }
}
