class DateFormatter {
  /// Converts ISO date string or raw string into a human-readable relative time
  static String formatPostedDate(String dateStr) {
    if (dateStr.isEmpty) return 'Recently';

    try {
      final DateTime postedDate = DateTime.parse(dateStr).toLocal();
      final DateTime now = DateTime.now();
      final Duration difference = now.difference(postedDate);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 30) {
        return '${difference.inDays}d ago';
      } else {
        return '${postedDate.day}/${postedDate.month}/${postedDate.year}';
      }
    } catch (e) {
      // Fallback for pre-formatted strings e.g. "Just now", "2 days ago"
      return dateStr;
    }
  }
}
