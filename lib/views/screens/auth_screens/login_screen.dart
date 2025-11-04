import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/utils/app_validators.dart';
import 'package:gratitude_garden/views/screens/auth_screens/sign_up_screen.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/custom_text_form_field.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(top: 100.h),
            child: Card(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.sp, 76.sp, 16.sp, 28.sp),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Sign in to your Gratitude Garden',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      SizedBox(height: 20.h),
                      CustomTextFormField(
                        controller: emailController,
                        validator: AppValidators.validateEmail,
                        labelText: 'Email Address',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: 12.h),
                      CustomTextFormField(
                        controller: passwordController,
                        validator: AppValidators.validatePassword,
                        labelText: 'Password',
                        prefixIcon: Icons.lock_outline,
                        isPassword: true,
                      ),
                      SizedBox(height: 30.h),
                      GetBuilder<AuthController>(
                        init: Get.find<AuthController>(),
                        builder: (authController) {
                          return CustomButton(
                            buttonText: 'Login',
                            isLoading: authController.isLoading,
                            onTap: () {
                              if (_formKey.currentState!.validate()) {
                                authController.signIn(
                                  email: emailController.text.trim(),
                                  password: passwordController.text.trim(),
                                );
                              }
                            },
                          );
                        },
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          GestureDetector(
                            onTap: () => Get.to(() => SignUpScreen()),
                            child: Text(
                              'Sign Up',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      GestureDetector(
                        onTap: () {
                          // TODO: Implement forgot password functionality
                        },
                        child: Text(
                          'Forgot Password?',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
