import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/views/screens/auth_screens/login_screen.dart';
import 'package:introduction_screen/introduction_screen.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      globalBackgroundColor: Theme.of(context).scaffoldBackgroundColor,
      pages: [
        PageViewModel(
          title: "Welcome to Gratitude Garden",
          body: "Grow your garden with daily gratitude entries 🌸",
          image: Center(
            child: Container(
              margin: EdgeInsets.only(top: 40.h, left: 20.w, right: 20.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/onboarding/onboarding1.jpeg',
                fit: BoxFit.cover,
                height: 400.h,
                width: double.infinity,
              ),
            ),
          ),
          decoration: const PageDecoration(imageFlex: 3, bodyFlex: 1),
        ),
        PageViewModel(
          title: "Attach Flowers",
          body:
              "Attach flowers to each gratitude and watch your garden bloom 🌼",
          image: Center(
            child: Container(
              margin: EdgeInsets.only(top: 40.h, left: 20.w, right: 20.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/onboarding/onboarding2.jpeg',
                fit: BoxFit.cover,
                height: 400.h,
                width: double.infinity,
              ),
            ),
          ),
          decoration: const PageDecoration(imageFlex: 3, bodyFlex: 1),
        ),
        PageViewModel(
          title: "Share with Friends",
          body: "Invite friends to join your garden and spread positivity 🌿",
          image: Center(
            child: Container(
              margin: EdgeInsets.only(top: 40.h, left: 20.w, right: 20.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/onboarding/onboarding3.png',
                fit: BoxFit.cover,
                height: 400.h,
                width: double.infinity,
              ),
            ),
          ),
          decoration: const PageDecoration(imageFlex: 3, bodyFlex: 1),
        ),
      ],
      onDone: () async {
        await Get.find<AuthController>().markOnboardingComplete();
        Get.offAll(() => LoginScreen());
      },
      onSkip: () async {
        await Get.find<AuthController>().markOnboardingComplete();
        Get.offAll(() => LoginScreen());
      },
      showSkipButton: true,
      skip: const Text("Skip"),
      next: const Icon(Icons.arrow_forward),
      done: const Text("Start", style: TextStyle(fontWeight: FontWeight.w600)),
      dotsDecorator: const DotsDecorator(
        size: Size(10, 10),
        activeSize: Size(22, 10),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(25.0)),
        ),
      ),
    );
  }
}
