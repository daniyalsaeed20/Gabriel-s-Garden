import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

extension DateExtentions on Timestamp{
 bool  get  isToday => DateFormat('dd-mm-yyyy').format(toDate()) == DateFormat('dd-mm-yyyy').format(DateTime.now());
 String get toStringDateOnly => DateFormat('dd-MM-yyyy').format(toDate());
 String get toWeekDay => DateFormat('EEEE').format(toDate());
}