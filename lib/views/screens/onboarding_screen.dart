import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/views/screens/auth_screens/login_screen.dart';
import 'package:introduction_screen/introduction_screen.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return IntroductionScreen(
      pages: [
        PageViewModel(
          title: "Welcome to Gratitude Garden",
          body: "Grow your garden with daily gratitude entries 🌸",
          image: Image.asset('assets/images/onboarding1.png'),
        ),
        PageViewModel(
          title: "Attach Flowers",
          body:
              "Attach flowers to each gratitude and watch your garden bloom 🌼",
          image: Image.asset('assets/images/onboarding2.png'),
        ),
        PageViewModel(
          title: "Share with Friends",
          body: "Invite friends to join your garden and spread positivity 🌿",
          image: Image.asset('assets/images/onboarding3.png'),
        ),
      ],
      onDone: () async {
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
