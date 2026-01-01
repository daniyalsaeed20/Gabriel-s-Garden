import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/user_model.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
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
    final size = radius! * 2;

    return Container(
      // padding: EdgeInsets.all(8.r),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: ClipOval(
        child: userModel != null
            ? ModularAvatar.fromUser(userModel!, size: size)
            : avatarPath != null
            ? Image.asset(
                avatarPath!,
                width: size,
                height: size,
                fit: BoxFit.cover,
              )
            : Container(width: size, height: size, color: Colors.white),
      ),
    );
  }
}
