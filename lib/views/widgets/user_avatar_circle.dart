import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class UserAvatar extends StatelessWidget {
  UserAvatar({super.key, required this.avatarPath, this.radius});

  final String avatarPath;
  double? radius;

  @override
  Widget build(BuildContext context) {
    radius ??= 43.r;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      child: CircleAvatar(
        radius: (radius!) - (3.r),
        backgroundColor: Colors.white,
        backgroundImage: AssetImage(avatarPath),
      ),
    );
  }
}
