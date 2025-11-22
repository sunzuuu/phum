// lib/models/history_entry.dart
class HistoryEntry {
  final String dateLabel;
  final double ec;
  final double waterL;
  final double fertCc;

  const HistoryEntry({
    required this.dateLabel,
    required this.ec,
    required this.waterL,
    required this.fertCc,
  });
}
