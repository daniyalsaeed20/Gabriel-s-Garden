import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _bounceController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutBack),
    );

    _bounceAnimation = Tween<double>(begin: 0.0, end: 10.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    _fadeController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), () {
        Get.put(AuthController(), permanent: true);
      });
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundGreen,
      body: Container(
        height: double.infinity,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Garden background
            Image.asset(
              AppImages.garden,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink();
              },
            ),
             Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.2)),
            ),
            // Loading content
            AnimatedBuilder(
              animation: Listenable.merge([_fadeController, _bounceController]),
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Transform.translate(
                      offset: Offset(0, -_bounceAnimation.value),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Gabrielle\'s Garden',
                            // style: Theme.of(context).textTheme.headlineLarge
                            //     ?.copyWith(
                            //       color: AppTheme.textDark,
                            //       fontWeight: FontWeight.w700,
                            //     ),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppTheme.surfaceWhite,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 28.sp,
                                  letterSpacing: 0.5,
                                  height: 1.2,
                                ),
                            textAlign: TextAlign.left,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'Loading your garden... 🌱',
                            // style: Theme.of(context).textTheme.bodyLarge
                            //     ?.copyWith(
                            //       color: AppTheme.textMedium,
                            //       fontSize: 18.sp,
                            //     ),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: AppTheme.surfaceWhite,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20.sp,
                                  letterSpacing: 0.5,
                                  height: 1.2,
                                ),
                            textAlign: TextAlign.left,
                          ),
                          SizedBox(height: 32.h),
                          SizedBox(
                            width: 200.w,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20.r),
                              child: LinearProgressIndicator(
                                minHeight: 8.h,
                                backgroundColor: AppTheme.surfaceWhite
                                    .withOpacity(0.3),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.surfaceWhite,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
