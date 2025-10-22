import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

extension DateExtentions on Timestamp{
 bool  get  isToday => DateFormat('dd-mm-yyyy').format(toDate()) == DateFormat('dd-mm-yyyy').format(DateTime.now());
 String get toStringDateOnly => DateFormat('dd-MM-yyyy').format(toDate());
 String get toWeekDay => DateFormat('EEEE').format(toDate());
}

extension TimeAgo on DateTime {
  String timeAgo() {
    final now = DateTime.now();
    final diff = now.difference(this);

    if (diff.inSeconds < 60) {
      return "just now";
    } else if (diff.inMinutes < 60) {
      return "${diff.inMinutes} ${diff.inMinutes == 1 ? 'minute' : 'minutes'} ago";
    } else if (diff.inHours < 24) {
      return "${diff.inHours} ${diff.inHours == 1 ? 'hour' : 'hours'} ago";
    } else if (diff.inDays < 7) {
      return "${diff.inDays} ${diff.inDays == 1 ? 'day' : 'days'} ago";
    } else if (diff.inDays < 30) {
      final weeks = (diff.inDays / 7).floor();
      return "$weeks ${weeks == 1 ? 'week' : 'weeks'} ago";
    } else if (diff.inDays < 365) {
      final months = (diff.inDays / 30).floor();
      return "$months ${months == 1 ? 'month' : 'months'} ago";
    } else {
      final years = (diff.inDays / 365).floor();
      return "$years ${years == 1 ? 'year' : 'years'} ago";
    }
  }

  /// Optional: If the time difference is too small, show time instead of "ago"
  String timeOrDate() {
    final now = DateTime.now();
    final diff = now.difference(this);

    if (diff.inHours < 12) {
      // show time like 10:30 AM
      final hour = this.hour % 12 == 0 ? 12 : this.hour % 12;
      final minute = this.minute.toString().padLeft(2, '0');
      final period = this.hour >= 12 ? 'PM' : 'AM';
      return "$hour:$minute $period";
    } else if (diff.inDays < 7) {
      // show "3 days ago"
      return timeAgo();
    } else {
      // show actual date
      return "${this.day.toString().padLeft(2, '0')}/${this.month.toString().padLeft(2, '0')}/${this.year}";
    }
  }
}
