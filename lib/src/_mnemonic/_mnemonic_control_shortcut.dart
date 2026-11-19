part of '_mnemonic.dart';

/// Centralized platform-adaptive shortcut definition and key-matching helper
/// for screen-level custom buttons wrapped with [MnemonicControl].
///
/// Uses [MnemonicModifier.primaryShift] by default:
/// - Windows / Linux: `Ctrl + Shift + <Key>`
/// - macOS / iOS: `⌘ + Shift + <Key>`
class MnemonicControlShortcut {
  /// Default platform-adaptive modifier for all [MnemonicControl] widgets.
  static const MnemonicModifier defaultModifier = MnemonicModifier.primaryShift;

  /// Semantic shortcut group used in help dialogs and cheat sheets.
  static const MnemonicShortcutGroup group =
      MnemonicShortcutGroup.customControls;

  final String normalizedKey;
  final MnemonicModifier modifier;

  MnemonicControlShortcut({
    required String mnemonicKey,
    this.modifier = defaultModifier,
  }) : normalizedKey = normalizeKey(mnemonicKey);

  /// Normalizes a user-provided mnemonic key (e.g., `'x'` -> `'X'`).
  static String normalizeKey(String rawKey) {
    return rawKey.trim().toUpperCase();
  }

  /// Resolves the corresponding [LogicalKeyboardKey] for a single alphanumeric
  /// key (`'A'..'Z'` or `'0'..'9'`), or returns `null` if unsupported.
  static LogicalKeyboardKey? logicalKeyFor(String mnemonicKey) {
    final String key = normalizeKey(mnemonicKey);
    return _labelToLogicalKey[key];
  }

  /// Extracts the normalized mnemonic character (`'A'..'Z'` or `'0'..'9'`) if
  /// [event] and [keyboard] match [modifier] on a [KeyDownEvent].
  ///
  /// Ignores [KeyRepeatEvent] so holding the shortcut down will not repeatedly
  /// trigger custom screen actions.
  static String? matchPressedKey(
    KeyEvent event,
    HardwareKeyboard keyboard, {
    MnemonicModifier modifier = defaultModifier,
  }) {
    if (event is! KeyDownEvent) return null;
    if (!modifier.isPressed(keyboard)) return null;

    final String? byLogical = _logicalKeyToLabel[event.logicalKey];
    if (byLogical != null) {
      return byLogical;
    }

    final String? physicalName = event.physicalKey.debugName;
    if (physicalName != null) {
      if (physicalName.startsWith('Key ') && physicalName.length == 5) {
        final String letter = physicalName.substring(4).toUpperCase();
        if (_labelToLogicalKey.containsKey(letter)) {
          return letter;
        }
      } else if (physicalName.startsWith('Digit ') &&
          physicalName.length == 7) {
        final String digit = physicalName.substring(6);
        if (_labelToLogicalKey.containsKey(digit)) {
          return digit;
        }
      }
    }

    return null;
  }

  /// Returns `true` when the user presses the mnemonic peek/highlight shortcut
  /// (`Ctrl + Shift + ?` on Windows/Linux, `Cmd + Shift + ?` on macOS).
  static bool isPeekShortcut(
    KeyEvent event,
    HardwareKeyboard keyboard, {
    MnemonicModifier modifier = defaultModifier,
  }) {
    if (event is! KeyDownEvent) return false;
    if (!modifier.isPressed(keyboard)) return false;

    return event.logicalKey == LogicalKeyboardKey.slash ||
        event.logicalKey == LogicalKeyboardKey.question ||
        event.physicalKey == PhysicalKeyboardKey.slash ||
        event.logicalKey.keyLabel == '?';
  }

  /// Evaluates whether [event] and [keyboard] trigger this specific shortcut.
  bool matches(KeyEvent event, HardwareKeyboard keyboard) {
    if (normalizedKey.isEmpty) return false;
    final String? pressed = matchPressedKey(
      event,
      keyboard,
      modifier: modifier,
    );
    return pressed == normalizedKey;
  }

  /// Builds a Flutter [SingleActivator] if [normalizedKey] maps to a known
  /// [LogicalKeyboardKey].
  SingleActivator? toActivator({TargetPlatform? platform}) {
    final LogicalKeyboardKey? key = logicalKeyFor(normalizedKey);
    if (key == null) return null;
    return modifier.toActivator(key, platform: platform, includeRepeats: false);
  }

  /// Returns the platform-adapted shortcut label
  /// (e.g., `"⌘ + Shift + X"` on macOS, `"Ctrl + Shift + X"` on Windows/Linux).
  String get shortcutLabel {
    if (modifier == MnemonicModifier.none) {
      return normalizedKey;
    }
    return '${modifier.label} + $normalizedKey';
  }

  /// Returns individual keycap tokens for rendering visual key badges
  /// (e.g., `['⌘', 'Shift', 'X']` on macOS or `['Ctrl', 'Shift', 'X']` on Windows).
  List<String> get keyCaps {
    if (modifier == MnemonicModifier.none) {
      return [normalizedKey];
    }
    return [...modifier.label.split('+').map((e) => e.trim()), normalizedKey];
  }

  /// Formats a base tooltip with the shortcut suffix, e.g., `"Search 'm' (⌘ + Shift + M)"`.
  String formatTooltip(String baseTooltip) => '$baseTooltip ($shortcutLabel)';

  /// Converts this custom control shortcut into a [MnemonicShortcutDescriptor]
  /// under [MnemonicShortcutGroup.customControls].
  MnemonicShortcutDescriptor toDescriptor(String actionLabel) {
    return MnemonicShortcutDescriptor(
      group: group,
      actionLabel: actionLabel,
      keyCaps: keyCaps,
    );
  }

  static const Map<String, LogicalKeyboardKey> _labelToLogicalKey = {
    'A': LogicalKeyboardKey.keyA,
    'B': LogicalKeyboardKey.keyB,
    'C': LogicalKeyboardKey.keyC,
    'D': LogicalKeyboardKey.keyD,
    'E': LogicalKeyboardKey.keyE,
    'F': LogicalKeyboardKey.keyF,
    'G': LogicalKeyboardKey.keyG,
    'H': LogicalKeyboardKey.keyH,
    'I': LogicalKeyboardKey.keyI,
    'J': LogicalKeyboardKey.keyJ,
    'K': LogicalKeyboardKey.keyK,
    'L': LogicalKeyboardKey.keyL,
    'M': LogicalKeyboardKey.keyM,
    'N': LogicalKeyboardKey.keyN,
    'O': LogicalKeyboardKey.keyO,
    'P': LogicalKeyboardKey.keyP,
    'Q': LogicalKeyboardKey.keyQ,
    'R': LogicalKeyboardKey.keyR,
    'S': LogicalKeyboardKey.keyS,
    'T': LogicalKeyboardKey.keyT,
    'U': LogicalKeyboardKey.keyU,
    'V': LogicalKeyboardKey.keyV,
    'W': LogicalKeyboardKey.keyW,
    'X': LogicalKeyboardKey.keyX,
    'Y': LogicalKeyboardKey.keyY,
    'Z': LogicalKeyboardKey.keyZ,
    '0': LogicalKeyboardKey.digit0,
    '1': LogicalKeyboardKey.digit1,
    '2': LogicalKeyboardKey.digit2,
    '3': LogicalKeyboardKey.digit3,
    '4': LogicalKeyboardKey.digit4,
    '5': LogicalKeyboardKey.digit5,
    '6': LogicalKeyboardKey.digit6,
    '7': LogicalKeyboardKey.digit7,
    '8': LogicalKeyboardKey.digit8,
    '9': LogicalKeyboardKey.digit9,
  };

  static final Map<LogicalKeyboardKey, String> _logicalKeyToLabel = {
    for (final entry in _labelToLogicalKey.entries) entry.value: entry.key,
  };
}
