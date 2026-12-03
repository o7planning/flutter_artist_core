import '../../flutter_artist_core.dart';

/// Adapter contract allowing applications to load their hierarchical [AppCatalog]
/// during session initialization (both on cold-start auto-login and explicit login).
///
/// If [performLoadAppCatalog] throws an exception or fails, the framework treats
/// session/catalog bootstrap as unsuccessful so the app does not enter a half-ready state.
interface class FlutterArtistAppCatalogAdapter<
  USER extends ILoggedInUser,
  GLOBAL_DATA extends IGlobalData
> {
  /// Loads the [AppCatalog] permitted for the authenticated [loggedInUser]
  /// and resolved [globalData].
  Future<AppCatalog> performLoadAppCatalog({
    required USER loggedInUser,
    required GLOBAL_DATA globalData,
  }) async {
    throw UnimplementedError();
  }
}
