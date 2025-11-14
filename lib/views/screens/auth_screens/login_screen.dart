import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/utils/app_validators.dart';
import 'package:gratitude_garden/views/screens/auth_screens/sign_up_screen.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/custom_text_form_field.dart';
import 'package:gratitude_garden/views/widgets/forgot_password_popup.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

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
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _showForgotPasswordPopup() {
    Get.dialog(const ForgotPasswordPopup(), barrierDismissible: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGreen,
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
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24.w),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 40.h),
                        // Welcome title
                        Text(
                          'Ready to grow your garden? 🌿',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 40.sp,
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.5),
                                    blurRadius: 8.r,
                                    offset: Offset(0, 2.h),
                                  ),
                                ],
                              ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12.h),
                        // Friendly subtitle
                        Text(
                          'Your garden missed you! 🌸',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: Colors.white.withOpacity(0.95),
                                fontWeight: FontWeight.w600,
                                fontSize: 18.sp,
                                letterSpacing: 0.3,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.4),
                                    blurRadius: 6.r,
                                    offset: Offset(0, 2.h),
                                  ),
                                ],
                              ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 48.h),
                        // Email field
                        CustomTextFormField(
                          controller: emailController,
                          validator: AppValidators.validateEmail,
                          hintText: 'What is your email?',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          fillColor: AppTheme.surfaceWhite,
                          borderColor: AppTheme.surfaceWhite,
                          prefixIconColor: AppTheme.secondaryOrange,
                        ),
                        SizedBox(height: 20.h),
                        // Password field
                        CustomTextFormField(
                          controller: passwordController,
                          validator: AppValidators.validatePassword,
                          hintText: 'What is your password?',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          fillColor: AppTheme.surfaceWhite,
                          borderColor: AppTheme.surfaceWhite,
                          prefixIconColor: AppTheme.secondaryOrange,
                        ),

                        SizedBox(height: 32.h),
                        // Login button
                        GetBuilder<AuthController>(
                          init: Get.find<AuthController>(),
                          builder: (authController) {
                            return CustomButton(
                              buttonText: 'Login to My Garden',
                              isLoading: authController.isLoading,
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  authController.signIn(
                                    email: emailController.text.trim(),
                                    password: passwordController.text.trim(),
                                  );
                                }
                              },

                              isAnimatedButton: false,
                              buttonColor: AppTheme.secondaryOrange,
                            );
                          },
                        ),
                        SizedBox(height: 60.h),
                        // Forgot password button
                        TextButton(
                          onPressed: _showForgotPasswordPopup,
                          child: Text(
                            'Forgot Password? 🔑',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16.sp,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.5),
                                      blurRadius: 6.r,
                                      offset: Offset(0, 2.h),
                                    ),
                                  ],
                                ),
                          ),
                        ),
                        SizedBox(height: 28.h),

                        // Sign up link
                        Text(
                          "Is it your first time here? ",
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withOpacity(0.5),
                                    blurRadius: 6.r,
                                    offset: Offset(0, 2.h),
                                  ),
                                ],
                              ),
                        ),
                        GestureDetector(
                          onTap: () => Get.to(() => const SignUpScreen()),
                          child: Text(
                            'Sign Up',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20.sp,
                                  decoration: TextDecoration.underline,
                                  decorationColor: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.5),
                                      blurRadius: 6.r,
                                      offset: Offset(0, 2.h),
                                    ),
                                  ],
                                ),
                          ),
                        ),

                        SizedBox(height: 20.h),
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
