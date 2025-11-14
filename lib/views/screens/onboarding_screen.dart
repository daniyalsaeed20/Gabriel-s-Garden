import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/views/screens/auth_screens/login_screen.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: 'Hi! This is Gabrielle\'s Garden!',
      description:
          'Tell us what makes you happy! Your garden will grow big and beautiful!',
      gradientColors: [AppTheme.accentBlue, AppTheme.accentBlueLight],
      imagePath: AppImages.onboarding1,
    ),
    OnboardingPageData(
      title: 'Get Pretty Flowers!',
      description: 'Answer fun questions! Get special flowers for your garden!',
      gradientColors: [AppTheme.accentBlue, AppTheme.accentBlueLight],

      // gradientColors: [AppTheme.primaryGreen, AppTheme.primaryGreenLight],
      imagePath: AppImages.onboarding2,
    ),
    OnboardingPageData(
      title: 'Play with Friends!',
      description: 'Ask your friends to play too! Have fun together!',
      gradientColors: [AppTheme.accentBlue, AppTheme.accentBlueLight],
      // gradientColors: [AppTheme.accentPink, AppTheme.accentPurple],
      imagePath: AppImages.onboarding3,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    await Get.find<AuthController>().markOnboardingComplete();
    Get.offAll(() => LoginScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Garden background
          Positioned.fill(
            child: Image.asset(
              AppImages.garden,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(color: AppTheme.backgroundGreen);
              },
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.2)),
          ),
          // Content overlay
          SafeArea(
            child: Column(
              children: [
                // Skip button
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10.r,
                            ),
                          ],
                        ),
                        child: TextButton(
                          onPressed: _skipOnboarding,
                          child: Text(
                            'Skip',
                            style: GoogleFonts.nunito(
                              fontSize: 22.sp,
                              letterSpacing: 0.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accentBlue,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Page view
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const ClampingScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: _pages.length,
                    itemBuilder: (context, index) {
                      return _buildPage(_pages[index]);
                    },
                  ),
                ),
                // Page indicators and buttons
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Page indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _pages.length,
                        (index) => _buildPageIndicator(index == _currentPage),
                      ),
                    ),
                    SizedBox(height: 32.h),
                    // Next/Start button
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: GestureDetector(
                        onTap: _nextPage,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 18.h),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _pages[_currentPage].gradientColors,
                            ),
                            borderRadius: BorderRadius.circular(28.r),
                            boxShadow: [
                              BoxShadow(
                                color: _pages[_currentPage].gradientColors.first
                                    .withOpacity(0.4),
                                blurRadius: 16.r,
                                spreadRadius: 3.r,
                                offset: Offset(0, 6.h),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _currentPage == _pages.length - 1
                                    ? 'Let\'s Start! 🌱'
                                    : 'Next',
                                style: GoogleFonts.nunito(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              if (_currentPage < _pages.length - 1) ...[
                                SizedBox(width: 12.w),
                                Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white,
                                  size: 24.r,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingPageData pageData) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                MediaQuery.of(context).size.height -
                MediaQuery.of(context).padding.top -
                MediaQuery.of(context).padding.bottom -
                200.h, // Account for skip button and bottom controls
          ),
          child: Column(
            children: [
              SizedBox(height: 20.h),
              // Big image at top
              Container(
                height: 300.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 24.r,
                      spreadRadius: 4.r,
                      offset: Offset(0, 8.h),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  pageData.imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              SizedBox(height: 32.h),
              // Content section
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  Text(
                    pageData.title,
                    style: GoogleFonts.fredoka(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.5,
                      height: 1.2,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8.r,
                          offset: Offset(0, 2.h),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  // Description
                  Text(
                    pageData.description,
                    style: GoogleFonts.nunito(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.5,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 8.r,
                          offset: Offset(0, 2.h),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator(bool isActive) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      width: isActive ? 32.w : 12.w,
      height: 12.h,
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.surfaceWhite
            : AppTheme.surfaceWhite.withOpacity(0.6),
        borderRadius: BorderRadius.circular(6.r),
      ),
    );
  }
}

class OnboardingPageData {
  final String title;
  final String description;
  final List<Color> gradientColors;
  final String imagePath;

  OnboardingPageData({
    required this.title,
    required this.description,
    required this.gradientColors,
    required this.imagePath,
  });
}
