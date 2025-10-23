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
      backgroundColor: Theme.of(context).colorScheme.secondary,
      child: CircleAvatar(
        radius: (radius!) - (3.r),
        backgroundColor: Theme.of(context).colorScheme.secondary,
        backgroundImage: AssetImage(avatarPath),
      ),
    );
  }
}
