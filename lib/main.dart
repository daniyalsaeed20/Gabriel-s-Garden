import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/settings_controller.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/views/screens/splash_screen.dart';
import 'package:device_preview/device_preview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Initialize SettingsController to start background music if enabled
  Get.put(SettingsController(), permanent: true);
  runApp(
    // DevicePreview(
    //   enabled: true,
    //   tools: const [...DevicePreview.defaultTools],
    //   builder: (context) =>
    const MyApp(),
    // ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    final settingsController = Get.find<SettingsController>();

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        // App is going to background
        settingsController.pauseMusic();
        break;
      case AppLifecycleState.resumed:
        // App is coming to foreground
        settingsController.resumeMusic();
        break;
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App is being terminated or hidden
        settingsController.pauseMusic();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,

      builder: (context, child) => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Gabrielle\'s Garden',
        theme: AppTheme.lightTheme,
        defaultTransition: Transition.fadeIn,
        transitionDuration: const Duration(milliseconds: 300),
        home: SplashScreen(),
      ),
    );
  }
}
