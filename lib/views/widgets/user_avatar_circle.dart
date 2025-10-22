
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/utils/app_images.dart';

class UserAvatar extends StatelessWidget {
   UserAvatar({
    super.key,
this.radius
  });

  double? radius;

  @override
  Widget build(BuildContext context) {
    radius ??= 43.r;
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(
        context,
      ).colorScheme.secondary,
      child: CircleAvatar(
        radius: (radius!)-(3.r),
        backgroundColor: Theme.of(
          context,
        ).colorScheme.secondary,
        backgroundImage: AssetImage(AppImages.avatar),
      ),
    );
  }
}
