/// Genre name with its track count.
class GenreBucket {
  const GenreBucket({required this.name, required this.trackCount});

  final String name;
  final int trackCount;
}

/// Sentinel genre label used when tags are missing.
const unknownGenreKey = 'Unknown';
