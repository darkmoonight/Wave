/// Progress of a library scan; [error] is set when the scan failed.
class ScanProgress {
  const ScanProgress({
    required this.processed,
    required this.total,
    this.currentPath,
    this.error,
  });

  final int processed;
  final int total;
  final String? currentPath;
  final Object? error;

  double get fraction => total == 0 ? 0 : processed / total;
}
