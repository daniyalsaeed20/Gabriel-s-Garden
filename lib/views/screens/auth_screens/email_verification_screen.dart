import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _checkVerification() async {
    final authController = Get.find<AuthController>();
    await authController.checkEmailVerification();
  }

  Future<void> _resendEmail() async {
    final authController = Get.find<AuthController>();
    await authController.resendVerificationEmail();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '';

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // Garden background - full screen
            Positioned.fill(
              child: Image.asset(
                AppImages.garden,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppTheme.accentBlue, AppTheme.accentBlueLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  );
                },
              ),
            ),
            // Semi-transparent overlay for readability
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.2)),
            ),
            // Content
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(24.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 80.h),

                        // Title
                        Text(
                          'Check Your Email!',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 40.sp,
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.5),
                                    blurRadius: 10.r,
                                    offset: Offset(0, 3.h),
                                  ),
                                ],
                              ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 24.h),
                        // Simple explanation card
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 28.h,
                          ),
                          // margin: EdgeInsets.symmetric(horizontal: 10.w),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceWhite.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(28.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20.r,
                                spreadRadius: 4.r,
                                offset: Offset(0, 8.h),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Main message
                              Text(
                                'We sent you a verification email!',
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      color: AppTheme.textDark,
                                      fontSize: 26.sp,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 16.h),
                              // Email address in a highlighted box
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 20.w,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: AppTheme.accentBlue.withOpacity(0.3),
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Text(
                                    //   '📬',
                                    //   style: TextStyle(fontSize: 20.sp),
                                    // ),
                                    // SizedBox(width: 10.w),
                                    Flexible(
                                      child: Text(
                                        email,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(
                                              color: AppTheme.accentBlue,
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 24.h),
                              // Divider
                              Container(
                                height: 1.h,
                                width: double.infinity,
                                color: AppTheme.textMedium.withOpacity(0.2),
                              ),
                              SizedBox(height: 24.h),
                              // Instructions
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('💡', style: TextStyle(fontSize: 24.sp)),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Text(
                                      'Ask a grown-up to help you check your email. Don\'t forget to check your spam folder too!',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: AppTheme.textMedium,
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.w600,
                                            height: 1.5,
                                          ),
                                      textAlign: TextAlign.left,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 40.h),
                        // Single main button
                        GetBuilder<AuthController>(
                          builder: (authController) {
                            return Padding(
                              padding: EdgeInsets.symmetric(horizontal: 20.w),
                              child: CustomButton(
                                buttonText: 'I\'m Done! ✅',
                                isLoading: authController.isLoading,
                                onTap: _checkVerification,
                                buttonColor: AppTheme.accentBlueLight,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 20.h),
                        // Small text link for resend (less prominent)
                        TextButton(
                          onPressed: _resendEmail,
                          child: Text(
                            'Didn\'t get the email? Ask a grown-up to send it again',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 20.h),
                        // Small text link for resend (less prominent)
                        TextButton(
                          onPressed: () => Get.find<AuthController>().signOut(),
                          child: Text(
                            'Go Back to Login?',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppTheme.surfaceWhite,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 40.h),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
