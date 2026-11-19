part of '../../flutter_artist_core.dart';

class WarningInfo {
  final String warningMessage;
  final List<String>? warningDetails;
  final StackTrace? stackTrace;

  WarningInfo({
    required this.warningMessage,
    this.warningDetails,
    required this.stackTrace,
  });
}
