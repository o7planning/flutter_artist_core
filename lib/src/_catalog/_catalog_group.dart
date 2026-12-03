part of '__catalog.dart';

/// A group node organizing related [CatalogEntry]s (sub-groups or items).
final class CatalogGroup extends CatalogEntry {
  /// Child entries contained within this group.
  final List<CatalogEntry> children;

  /// Whether this group should be initially expanded when rendered as a TreeView.
  final bool expandedByDefault;

  const CatalogGroup({
    required super.id,
    required super.title,
    super.subtitle,
    super.iconKey,
    this.expandedByDefault = false,
    required this.children,
  });

  /// Returns a copy of this group with child groups ordered before items.
  CatalogGroup withGroupsFirst() {
    return CatalogGroup(
      id: id,
      title: title,
      subtitle: subtitle,
      iconKey: iconKey,
      expandedByDefault: expandedByDefault,
      children: AppCatalog._sortGroupsFirst(children),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return AppCatalogJsonParser.groupToJson(this);
  }
}
