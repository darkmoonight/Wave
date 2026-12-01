class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.sourceKind,
    required this.sourceId,
    this.title,
    this.subtitle,
    this.artworkUri,
    required this.playedAt,
    this.payloadJson,
  });

  final int id;
  final String sourceKind;
  final String sourceId;
  final String? title;
  final String? subtitle;
  final String? artworkUri;
  final DateTime playedAt;
  final String? payloadJson;
}
