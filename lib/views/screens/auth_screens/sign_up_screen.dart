import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/utils/app_validators.dart';
import 'package:gratitude_garden/views/screens/auth_screens/login_screen.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/custom_text_form_field.dart';

class SignUpScreen extends StatelessWidget {
  SignUpScreen({super.key});

  final _formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SingleChildScrollView(
          child: Padding(
            padding:  EdgeInsets.only(top: 100.h),
            child: Card(
              child: Padding(
                padding:  EdgeInsets.fromLTRB(16.sp, 76.sp, 16.sp, 28.sp),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Sign up for your Gratitude Garden',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      SizedBox(height: 20.h),
                      CustomTextFormField(
                        controller: fullNameController,
                        validator: AppValidators.validateFullName,
                        labelText: 'Full Name',
                        prefixIcon: Icons.person_outline,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.words,
                      ),
                      SizedBox(height: 12.h),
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
                      SizedBox(height: 12.h),
                      CustomTextFormField(
                        controller: confirmPasswordController,
                        validator: (value) => AppValidators.validateConfirmPassword(value, passwordController.text),
                        labelText: 'Confirm Password',
                        prefixIcon: Icons.lock_outline,
                        isPassword: true,
                      ),
                      SizedBox(height: 30.h),
                      GetBuilder<AuthController>(
                        init: Get.find<AuthController>(),
                        builder: (authController) {
                          return CustomButton(
                            buttonText: 'Sign Up',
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
                          );
                        },
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          GestureDetector(
                            onTap: () => Get.to(() => LoginScreen()),
                            child: Text(
                              'Login',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                        ],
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
