import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/utils/decor_items.dart';
import 'package:google_fonts/google_fonts.dart';

class UnlockDecorPage extends StatefulWidget {
  final DecorItemPlacement decorItem;
  final int decorIndex; // 0 = bush, 1 = tree, etc.

  const UnlockDecorPage({
    super.key,
    required this.decorItem,
    required this.decorIndex,
  });

  @override
  State<UnlockDecorPage> createState() => _UnlockDecorPageState();
}

class _UnlockDecorPageState extends State<UnlockDecorPage>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _bounceController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;
  ConfettiController? _confettiController;

  // Kid-friendly names and descriptions for each decor item
  // Order: Tree (10), Bench (20), Sign Board (30)
  final Map<int, Map<String, String>> _decorInfo = {
    0: {
      'name': 'Apple Tree',
      'message': 'Yay! You planted a special apple tree in your garden! 🌳🍎',
      'description':
          'You shared 10 things you\'re grateful for! Your tree is just a little sapling now, but it will grow bigger and bigger as you keep sharing your happy thoughts! Soon it will be full of yummy red apples!',
    },
    1: {
      'name': 'Bench',
      'message': 'Wonderful! A cozy bench appeared in your garden!',
      'description':
          'You shared 20 things you\'re grateful for! Now you can sit and enjoy your beautiful garden!',
    },
    2: {
      'name': 'Sign Board',
      'message': 'Wow! A special sign board appeared in your garden! 📋',
      'description':
          'You shared 30 things you\'re grateful for! Your garden is now complete and beautiful!',
    },
  };

  @override
  void initState() {
    super.initState();

    // Scale animation for the decor item
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    // Bounce animation for the decor item
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );

    // Confetti controller
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );

    // Start animations
    _scaleController.forward();
    _bounceController.repeat(reverse: true);

    // Start confetti after a short delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _confettiController?.play();
      });
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _bounceController.dispose();
    _confettiController?.dispose();
    super.dispose();
  }

  String _getDecorName() {
    return _decorInfo[widget.decorIndex]?['name'] ?? 'Special Item';
  }

  String _getMessage() {
    return _decorInfo[widget.decorIndex]?['message'] ??
        'You unlocked something special!';
  }

  String _getDescription() {
    return _decorInfo[widget.decorIndex]?['description'] ??
        'Keep sharing what makes you happy!';
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Animated background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.accentBlue.withOpacity(0.1),
                  AppTheme.primaryGreen.withOpacity(0.1),
                  AppTheme.accentPink.withOpacity(0.1),
                ],
              ),
            ),
          ),

          // Confetti celebration
          if (_confettiController != null) ...[
            // Top confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController!,
                blastDirection: pi / 2,
                maxBlastForce: 6,
                minBlastForce: 3,
                emissionFrequency: 0.04,
                numberOfParticles: 60,
                gravity: 0.1,
                shouldLoop: false,
                colors: const [
                  Colors.pink,
                  Colors.purple,
                  Colors.blue,
                  Colors.green,
                  Colors.yellow,
                  Colors.orange,
                  Colors.red,
                  Colors.cyan,
                ],
              ),
            ),
            // Left confetti
            Align(
              alignment: Alignment.centerLeft,
              child: ConfettiWidget(
                confettiController: _confettiController!,
                blastDirection: 0,
                maxBlastForce: 6,
                minBlastForce: 3,
                emissionFrequency: 0.04,
                numberOfParticles: 40,
                gravity: 0.1,
                shouldLoop: false,
                colors: const [
                  Colors.pink,
                  Colors.purple,
                  Colors.blue,
                  Colors.green,
                  Colors.yellow,
                  Colors.orange,
                  Colors.red,
                  Colors.cyan,
                ],
              ),
            ),
            // Right confetti
            Align(
              alignment: Alignment.centerRight,
              child: ConfettiWidget(
                confettiController: _confettiController!,
                blastDirection: pi,
                maxBlastForce: 6,
                minBlastForce: 3,
                emissionFrequency: 0.04,
                numberOfParticles: 40,
                gravity: 0.1,
                shouldLoop: false,
                colors: const [
                  Colors.pink,
                  Colors.purple,
                  Colors.blue,
                  Colors.green,
                  Colors.yellow,
                  Colors.orange,
                  Colors.red,
                  Colors.cyan,
                ],
              ),
            ),
          ],

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // // Celebration emoji and title
                  // AnimatedBuilder(
                  //   animation: _bounceAnimation,
                  //   builder: (context, child) {
                  //     return Transform.translate(
                  //       offset: Offset(
                  //         0,
                  //         -10 * sin(_bounceAnimation.value * 2 * pi),
                  //       ),
                  //       child: Text('🎉', style: TextStyle(fontSize: 80.sp)),
                  //     );
                  //   },
                  // ),
                  SizedBox(height: 20.h),

                  // Main message
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Text(
                      _getMessage(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.comicNeue(
                        fontSize: 32.sp,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                        height: 1.2,
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),

                  // Decor item image with scale animation
                  AnimatedBuilder(
                    animation: _scaleAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: AnimatedBuilder(
                          animation: _bounceAnimation,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(
                                0,
                                5 * sin(_bounceAnimation.value * 2 * pi),
                              ),
                              child: Container(
                                width: screenSize.width * 0.6,
                                height: screenSize.width * 0.6,
                                decoration: BoxDecoration(
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryGreen.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 20.r,
                                      spreadRadius: 5.r,
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  // Use tree with apples image for tree unlock (index 0)
                                  widget.decorIndex == 0
                                      ? AppImages.decorTreeWithApples
                                      : widget.decorItem.assetPath,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 30.h),

                  // Decor name
                  Text(
                    _getDecorName(),
                    style: GoogleFonts.comicNeue(
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentPurple,
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Description
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.w),
                    child: Text(
                      _getDescription(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.comicNeue(
                        fontSize: 18.sp,
                        color: Colors.black87,
                        height: 1.4,
                      ),
                    ),
                  ),
                  SizedBox(height: 50.h),

                  // Continue button
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40.w),
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 40.w,
                          vertical: 16.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        elevation: 8,
                      ),
                      child: Text(
                        'Yay! Continue 🌟',
                        style: GoogleFonts.comicNeue(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
