String formatBytes(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }
  if (bytes < 1048576) {
    final kb = (bytes / 1024).toStringAsFixed(1);
    return '$kb KB';
  }
  if (bytes < 1073741824) {
    final mb = (bytes / 1048576).toStringAsFixed(2);
    return '$mb MB';
  }
  final gb = (bytes / 1073741824).toStringAsFixed(2);
  return '$gb GB';
}

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);
  if (hours > 0) {
    return '${hours}h ${minutes}m ${seconds}s';
  }
  if (minutes > 0) {
    return '${minutes}m ${seconds}s';
  }
  return '${seconds}s';
}
