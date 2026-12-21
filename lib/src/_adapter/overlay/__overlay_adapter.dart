import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

part '_overlay_handler.dart';
part '_overlay_feedback.dart';
part '_toast_tone.dart';
part '_overlay_adapter_extension.dart';


/// Overlay and feedback abstraction consumed by `FlutterArtist`.
///
/// Preserves existing [FlutterArtistOverlayFeedback] toast/snackbar methods.
abstract interface class FlutterArtistOverlayAdapter
    implements FlutterArtistOverlayFeedback {
  /// Default scrim opacity applied when an operation visibly blocks the screen.
  static const double defaultScrimOpacity = 0.08;

  /// Runs [asyncFunction] behind a full-screen blocking overlay shield with
  /// a slim top [LinearProgressIndicator] (no center spinner).
  Future<dynamic> runWithOverlay({
    double opacity = defaultScrimOpacity,
    bool showLoadingIndicator = true,
    bool subtleIndicator = false,
    MouseCursor cursor = SystemMouseCursors.wait,
    Duration scrimDelay = const Duration(milliseconds: 120),
    Duration indicatorDelay = Duration.zero,
    required Future<dynamic> Function() asyncFunction,
  });

  /// Inserts a manual-lifetime overlay shield on the root [Overlay], optionally
  /// punching a clickable and unmasked hole via [resolveAllowedGlobalRect].
  FlutterArtistOverlayHandle showOverlay({
    double opacity = defaultScrimOpacity,
    bool showLoadingIndicator = true,
    bool subtleIndicator = false,
    MouseCursor cursor = SystemMouseCursors.wait,
    Duration scrimDelay = const Duration(milliseconds: 120),
    Duration indicatorDelay = Duration.zero,
    Rect? Function()? resolveAllowedGlobalRect,
    EdgeInsets cutoutPadding = const EdgeInsets.all(2),
    double cutoutBorderRadius = 6,
  });

  /// True while at least one full-screen (sealed) overlay shield is active.
  bool get isOverlayOpen;

  /// True while at least one cutout overlay (`OverlayX`) shield is active.
  bool get isCutoutOverlayOpen;

  /// True while any overlay shield (full-screen or cutout) is active.
  bool get isAnyOverlayOpen;

  void closeAllDialogs();
}
