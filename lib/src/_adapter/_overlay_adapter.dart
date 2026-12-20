import 'package:flutter/material.dart';

part '_overlay_feedback.dart';

part '_overlay_adapter_extension.dart';

/// Semantic visual tones for compact root-overlay toasts.
enum ToastTone {
  /// Informational or neutral feedback (e.g., copied, refreshed).
  info,

  /// Confirmation of a completed operation (e.g., saved).
  success,

  /// Non-blocking cautionary notice.
  warning,

  /// Failure notice or destructive operation feedback (e.g., deleted).
  error,
}

/// Full adapter contract implemented by concrete overlay providers.
///
/// Extends [FlutterArtistOverlayFeedback] with framework-level loading shields
/// and modal stack controls.
// Docs: [14863].
abstract interface class FlutterArtistOverlayAdapter
    implements FlutterArtistOverlayFeedback {
  /// Executes [asyncFunction] bounded inside a modal loading overlay mask.
  ///
  /// Set [showLoadingIndicator] to `false` for a transparent focus-safe pointer
  /// shield (e.g., while executing a `FilterModel` `onChanged` hook from an
  /// active `TextField` without flashing a spinner).
  Future<dynamic> runWithOverlay({
    double opacity = 0,
    bool showLoadingIndicator = true,
    required Future<dynamic> Function() asyncFunction,
  });

  /// Evaluates whether a global loading overlay mask is currently active.
  bool get isOverlayOpen;

  /// Instantly dismisses all active modal dialogs on the current navigator stack.
  void closeAllDialogs();
}
