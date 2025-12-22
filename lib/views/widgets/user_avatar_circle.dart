import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/views/widgets/modular_avatar.dart';

// ignore: must_be_immutable
class UserAvatar extends StatelessWidget {
  UserAvatar({super.key, this.avatarPath, this.userModel, this.radius});

  final String? avatarPath; // Deprecated - kept for backward compatibility
  final UserModel? userModel; // Preferred way - uses modular avatar
  double? radius;

  @override
  Widget build(BuildContext context) {
    radius ??= 43.r;
    final size = (radius! * 2) - (6.r); // Account for border

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white,
      child: CircleAvatar(
        radius: (radius!) - (3.r),
        backgroundColor: Colors.white,
        child: userModel != null
            ? ClipOval(child: ModularAvatar.fromUser(userModel!, size: size))
            : avatarPath != null
            ? ClipOval(
                child: Image.asset(
                  avatarPath!,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                ),
              )
            : Container(),
      ),
    );
  }
}
