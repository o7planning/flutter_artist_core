part of '__catalog.dart';

/// Describes non-fatal configuration issues encountered while building an
/// [AppCatalog] (such as duplicate `itemKey` or `routeKey` entries that were
/// skipped so user login and navigation are not blocked).
class CatalogWarningInfo {
  /// Human-readable summary suitable for snackbar notifications.
  final String message;

  /// Detailed conflict lines (e.g., which `itemKey` or `routeKey` collided and
  /// which entry was kept vs. skipped).
  final List<String> details;

  const CatalogWarningInfo({required this.message, this.details = const []});

  bool get hasWarnings => details.isNotEmpty || message.isNotEmpty;

  @override
  String toString() {
    if (details.isEmpty) return message;
    return '$message\n${details.join('\n')}';
  }
}
