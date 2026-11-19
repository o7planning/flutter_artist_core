part of '__catalog.dart';

/// A hierarchical folder node organizing sub-groups and [CatalogItem] references
/// by their stable [CatalogItem.itemKey]s.
final class CatalogGroup {
  /// Unique identifier of this group within the catalog hierarchy.
  final String id;

  /// Display label shown in Launchpad folders and TreeView group headers.
  final String title;

  /// Optional secondary description for this group.
  final String? subtitle;

  /// Logical icon identifier resolved by the UI layer.
  final String? iconKey;

  /// Whether this group should be initially expanded when rendered as a TreeView.
  final bool expandedByDefault;

  /// Nested sub-groups contained within this group.
  final List<CatalogGroup> groups;

  /// Ordered list of [CatalogItem.itemKey]s belonging to this group.
  final List<String> itemKeys;

  const CatalogGroup({
    required this.id,
    required this.title,
    this.subtitle,
    this.iconKey,
    this.expandedByDefault = false,
    this.groups = const [],
    this.itemKeys = const [],
  });

  CatalogGroup copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? iconKey,
    bool? expandedByDefault,
    List<CatalogGroup>? groups,
    List<String>? itemKeys,
  }) {
    return CatalogGroup(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      iconKey: iconKey ?? this.iconKey,
      expandedByDefault: expandedByDefault ?? this.expandedByDefault,
      groups: groups ?? this.groups,
      itemKeys: itemKeys ?? this.itemKeys,
    );
  }

  Map<String, dynamic> toJson() {
    return AppCatalogJsonParser.groupToJson(this);
  }
}
