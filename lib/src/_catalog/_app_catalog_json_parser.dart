part of '__catalog.dart';

/// Bidirectional JSON serializer and deserializer for normalized [AppCatalog]s
/// (`items` registry + hierarchical `groups` referencing `itemKeys`).
class AppCatalogJsonParser {
  const AppCatalogJsonParser._();

  /// Parses a raw JSON string into an [AppCatalog].
  static AppCatalog fromJsonString(String source) {
    final dynamic decoded = jsonDecode(source);
    if (decoded is Map<String, dynamic>) {
      return fromJson(decoded);
    }
    throw FormatException(
      'Expected a JSON object at root, but got ${decoded.runtimeType}.',
    );
  }

  /// Parses a JSON map into an [AppCatalog].
  static AppCatalog fromJson(Map<String, dynamic> json) {
    final int version = _readOptionalInt(json, 'version', path: r'$') ?? 1;

    final dynamic rawItems = json['items'] ?? json['catalogItems'] ?? const [];
    if (rawItems is! List<dynamic>) {
      throw FormatException(
        'Expected "items" to be a List, but got ${rawItems.runtimeType}.',
      );
    }

    final dynamic rawGroups = json['groups'] ?? const [];
    if (rawGroups is! List<dynamic>) {
      throw FormatException(
        'Expected "groups" to be a List, but got ${rawGroups.runtimeType}.',
      );
    }

    final List<String> rootItemKeys = _readOptionalStringList(
      json,
      'rootItemKeys',
      path: r'$',
    );

    return AppCatalog(
      version: version,
      items: _parseItemList(rawItems, path: r'$.items'),
      groups: _parseGroupList(rawGroups, path: r'$.groups'),
      rootItemKeys: rootItemKeys,
    );
  }

  /// Serializes an [AppCatalog] into a JSON-compatible map.
  static Map<String, dynamic> toJson(AppCatalog catalog) {
    return <String, dynamic>{
      'version': catalog.version,
      'items': catalog.items.map(itemToJson).toList(),
      'groups': catalog.groups.map(groupToJson).toList(),
      if (catalog.rootItemKeys.isNotEmpty) 'rootItemKeys': catalog.rootItemKeys,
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

    final dynamic rawSubGroups = json['groups'] ?? const <dynamic>[];
    if (rawSubGroups is! List<dynamic>) {
      throw FormatException(
        'Expected "groups" at $path to be a List, '
        'but got ${rawSubGroups.runtimeType}.',
      );
    }

    final List<String> itemKeys = _readOptionalStringList(
      json,
      'itemKeys',
      path: path,
    );

    return CatalogGroup(
      id: id,
      title: title,
      subtitle: subtitle,
      iconKey: iconKey,
      expandedByDefault: expandedByDefault,
      groups: _parseGroupList(rawSubGroups, path: '$path.groups'),
      itemKeys: itemKeys,
    );
  }

  /// Serializes a [CatalogGroup] into a JSON-compatible map.
  static Map<String, dynamic> groupToJson(CatalogGroup group) {
    return <String, dynamic>{
      'id': group.id,
      'title': group.title,
      if (group.subtitle != null) 'subtitle': group.subtitle,
      if (group.iconKey != null) 'iconKey': group.iconKey,
      if (group.expandedByDefault) 'expandedByDefault': true,
      if (group.groups.isNotEmpty)
        'groups': group.groups.map(groupToJson).toList(),
      if (group.itemKeys.isNotEmpty) 'itemKeys': group.itemKeys,
    };
  }

  /// Parses a [CatalogItem] from a JSON map.
  static CatalogItem itemFromJson(
    Map<String, dynamic> json, {
    String path = r'$',
  }) {
    final String itemKey = _readRequiredString(json, 'itemKey', path: path);
    final String title = _readRequiredString(json, 'title', path: path);
    final String routeKey = _readRequiredString(json, 'routeKey', path: path);
    final String? subtitle = _readOptionalString(json, 'subtitle', path: path);
    final String? description = _readOptionalString(
      json,
      'description',
      path: path,
    );
    final String? iconKey = _readOptionalString(json, 'iconKey', path: path);
    final String? moduleName = _readOptionalString(
      json,
      'moduleName',
      path: path,
    );
    final String? badge = _readOptionalString(json, 'badge', path: path);
    final List<String> keywords = _readOptionalStringList(
      json,
      'keywords',
      path: path,
    );

    return CatalogItem(
      itemKey: itemKey,
      title: title,
      routeKey: routeKey,
      subtitle: subtitle,
      description: description,
      iconKey: iconKey,
      moduleName: moduleName,
      keywords: keywords,
      badge: badge,
    );
  }

  /// Serializes a [CatalogItem] into a JSON-compatible map.
  static Map<String, dynamic> itemToJson(CatalogItem item) {
    return <String, dynamic>{
      'itemKey': item.itemKey,
      'title': item.title,
      'routeKey': item.routeKey,
      if (item.subtitle != null) 'subtitle': item.subtitle,
      if (item.description != null) 'description': item.description,
      if (item.iconKey != null) 'iconKey': item.iconKey,
      if (item.moduleName != null) 'moduleName': item.moduleName,
      if (item.keywords.isNotEmpty) 'keywords': item.keywords,
      if (item.badge != null) 'badge': item.badge,
    };
  }

  static List<CatalogItem> _parseItemList(
    List<dynamic> list, {
    required String path,
  }) {
    final List<CatalogItem> result = [];
    for (int i = 0; i < list.length; i++) {
      final dynamic element = list[i];
      final String itemPath = '$path[$i]';
      if (element is! Map<String, dynamic>) {
        throw FormatException(
          'Expected a JSON object at $itemPath, but got ${element.runtimeType}.',
        );
      }
      result.add(itemFromJson(element, path: itemPath));
    }
    return result;
  }

  static List<CatalogGroup> _parseGroupList(
    List<dynamic> list, {
    required String path,
  }) {
    final List<CatalogGroup> result = [];
    for (int i = 0; i < list.length; i++) {
      final dynamic element = list[i];
      final String itemPath = '$path[$i]';
      if (element is! Map<String, dynamic>) {
        throw FormatException(
          'Expected a JSON object at $itemPath, but got ${element.runtimeType}.',
        );
      }
      result.add(groupFromJson(element, path: itemPath));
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
