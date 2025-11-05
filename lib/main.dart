import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/settings_controller.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/views/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Initialize SettingsController to start background music if enabled
  Get.put(SettingsController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,

      builder: (context, child) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Gratitude Garden',
        theme: AppTheme.lightTheme,
        defaultTransition: Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 300),
        home: SplashScreen(),
      ),
    );
  }
}
