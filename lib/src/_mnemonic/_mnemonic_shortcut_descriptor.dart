part of '_mnemonic.dart';


/// Immutable UI-agnostic descriptor for a keyboard shortcut entry.
///
/// Shared between `flutter_artist_core`, `flutter_artist`, and `flutter_artist_commons_ui`
/// so any UI layer can render shortcut cheat sheets consistently.
class MnemonicShortcutDescriptor {
  final MnemonicShortcutGroup group;
  final String actionLabel;
  final List<String> keyCaps;

  const MnemonicShortcutDescriptor({
    required this.group,
    required this.actionLabel,
    required this.keyCaps,
  });
}
