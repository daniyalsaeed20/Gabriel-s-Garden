import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/utils/app_validators.dart';
import 'package:gratitude_garden/views/screens/auth_screens/login_screen.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/custom_text_form_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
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
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24.w),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 20.h),
                        // Welcome title
                        Text(
                          'Create Your Garden!',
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
                        SizedBox(height: 48.h),
                        // Name field
                        CustomTextFormField(
                          controller: fullNameController,
                          validator: AppValidators.validateFullName,
                          // labelText: 'Your Name',
                          hintText: 'What is your name?',
                          prefixIcon: Icons.person_outline,
                          keyboardType: TextInputType.text,
                          textCapitalization: TextCapitalization.words,
                          fillColor: AppTheme.surfaceWhite,
                          borderColor: AppTheme.surfaceWhite,
                          prefixIconColor: AppTheme.secondaryOrange,
                        ),
                        SizedBox(height: 20.h),
                        // Email field
                        CustomTextFormField(
                          controller: emailController,
                          validator: AppValidators.validateEmail,
                          // labelText: 'Your Email 📧',
                          hintText: 'what is your email?',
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
                          // labelText: 'Your Password 🔒',
                          hintText: 'Create a password',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          fillColor: AppTheme.surfaceWhite,
                          borderColor: AppTheme.surfaceWhite,
                          prefixIconColor: AppTheme.secondaryOrange,
                        ),
                        SizedBox(height: 20.h),
                        // Confirm Password field
                        CustomTextFormField(
                          controller: confirmPasswordController,
                          validator: (value) =>
                              AppValidators.validateConfirmPassword(
                                value,
                                passwordController.text,
                              ),
                          // labelText: '',
                          hintText: 'Type your password again',
                          prefixIcon: Icons.lock_outline,
                          isPassword: true,
                          fillColor: AppTheme.surfaceWhite,
                          borderColor: AppTheme.surfaceWhite,
                          prefixIconColor: AppTheme.secondaryOrange,
                        ),
                        SizedBox(height: 32.h),
                        // Sign up button
                        GetBuilder<AuthController>(
                          init: Get.find<AuthController>(),
                          builder: (authController) {
                            return CustomButton(
                              buttonText: 'Create My Garden',
                              isLoading: authController.isLoading,
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  authController.signUp(
                                    fullName: fullNameController.text,
                                    email: emailController.text,
                                    password: passwordController.text,
                                  );
                                }
                              },
                              buttonColor: AppTheme.secondaryOrange,
                            );
                          },
                        ),
                        SizedBox(height: 32.h),
                        // Login link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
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
                              onTap: () => Get.to(() => const LoginScreen()),
                              child: Text(
                                'Login',
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18.sp,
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
                          ],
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
