import '../../flutter_artist_core.dart';

/// Adapter contract allowing applications to load their hierarchical [AppCatalog]
/// and optional permission allow-list during session initialization (both on
/// cold-start auto-login and explicit login).
///
/// If [performLoadAppCatalog] or [performLoadPermittedCatalogItemKeys] throws an exception, the
/// framework treats session/catalog bootstrap as unsuccessful so the app does not
/// enter a half-ready state.
interface class FlutterArtistAppCatalogAdapter<
  USER extends ILoggedInUser,
  GLOBAL_DATA extends IGlobalData
> {
  /// Loads the [AppCatalog] structure for the authenticated [loggedInUser]
  /// and resolved [globalData].
  Future<AppCatalog> performLoadAppCatalog({
    required USER loggedInUser,
    required GLOBAL_DATA globalData,
  }) async {
    throw UnimplementedError();
  }

  /// Optional allow-list of permitted [CatalogItem.itemKey] values.
  ///
  /// Returning `null` means no extra client-side filtering is applied
  /// (assuming [performLoadAppCatalog] already returned only allowed items).
  /// Returning a non-null set filters [CatalogItem]s by [CatalogItem.itemKey]
  /// and prunes any [CatalogGroup]s that end up with no permitted items.
  Future<Set<String>?> performLoadPermittedCatalogItemKeys({
    required USER loggedInUser,
    required GLOBAL_DATA globalData,
  }) async {
    return null;
  }
}
