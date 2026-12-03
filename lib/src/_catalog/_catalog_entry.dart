part of '__catalog.dart';

/// Base sealed contract for an entry inside an [AppCatalog].
sealed class CatalogEntry {
  /// Unique identifier of this entry within the catalog.
  final String id;

  /// Display label shown in Launchpad tiles and TreeView rows.
  final String title;

  /// Optional secondary description or module code.
  final String? subtitle;

  /// Logical icon identifier resolved by the UI layer (kept as a String
  /// so the catalog remains cleanly serializable to JSON).
  final String? iconKey;

  const CatalogEntry({
    required this.id,
    required this.title,
    this.subtitle,
    this.iconKey,
  });

  /// Serializes this entry to a JSON-compatible map.
  Map<String, dynamic> toJson();
}
