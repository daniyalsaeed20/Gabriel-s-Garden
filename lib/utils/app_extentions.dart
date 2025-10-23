import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

extension DateExtentions on Timestamp{
 bool  get  isToday => DateFormat('dd-mm-yyyy').format(toDate()) == DateFormat('dd-mm-yyyy').format(DateTime.now());
 String get toStringDateOnly => DateFormat('dd-MM-yyyy').format(toDate());
 String get toWeekDay => DateFormat('EEEE').format(toDate());
}

extension TimestampExtensions on Timestamp {
  String timeAgo() {
    final dateTime = toDate();
    final now = DateTime.now();
    final diff = now.difference(dateTime);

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

  /// If it's too close, show time instead of "ago"
  String timeOrDate() {
    final dateTime = toDate();
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inHours < 12) {
      // Show time like 10:30 AM
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      return "$hour:$minute $period";
    } else if (diff.inDays < 7) {
      return timeAgo();
    } else {
      // Show actual date
      return "${dateTime.day.toString().padLeft(2, '0')}/"
             "${dateTime.month.toString().padLeft(2, '0')}/"
             "${dateTime.year}";
    }
  }
}
