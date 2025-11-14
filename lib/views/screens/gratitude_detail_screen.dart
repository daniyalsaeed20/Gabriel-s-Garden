import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:intl/intl.dart';

class GratitudeDetailScreen extends StatelessWidget {
  const GratitudeDetailScreen({super.key, required this.gratitude});

  final GratitudeEntryModel gratitude;

  bool _isFlowerLocked(FlowerModel flower) {
    final authController = Get.find<AuthController>();
    final unlockedIds = authController.userModel?.unlockedFlowers ?? [];
    final flowerIndex = FlowerController.allFlowers.indexWhere(
      (f) => f.name == flower.name,
    );
    return flowerIndex == -1 || !unlockedIds.contains(flowerIndex.toString());
  }

  @override
  Widget build(BuildContext context) {
    final FlowerModel flower = FlowerController.getFlowerByName(gratitude.attachedFlower) 
        ?? FlowerController.allFlowers.first;
    final isLocked = _isFlowerLocked(flower);
    
    return Scaffold(
      backgroundColor: AppTheme.backgroundGreen,
      appBar: AppBar(
        title: Text(
          'My Gratitude 🌸',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        centerTitle: true,
        backgroundColor: AppTheme.backgroundGreen,
        elevation: 0,
        iconTheme: IconThemeData(color: AppTheme.textDark, size: 28.r),
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Background
          Positioned.fill(
            child: Opacity(
              opacity: 0.2,
              child: Image.asset(
                AppImages.skyWhite,
                height: double.infinity,
                width: double.infinity,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: AppTheme.backgroundGreen);
                },
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Opacity(
              opacity: 0.8,
              child: Image.asset(
                AppImages.garden,
                width: double.infinity,
                fit: BoxFit.fitWidth,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          // Content
          SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Flower Image
                Center(
                  child: Container(
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryGreen.withOpacity(0.3),
                          blurRadius: 20.r,
                          spreadRadius: 5.r,
                        ),
                      ],
                    ),
                    child: isLocked
                        ? ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              0.2126, 0.7152, 0.0722, 0, 0, // Red channel
                              0.2126, 0.7152, 0.0722, 0, 0, // Green channel
                              0.2126, 0.7152, 0.0722, 0, 0, // Blue channel
                              0, 0, 0, 1, 0, // Alpha channel
                            ]),
                            child: Opacity(
                              opacity: 0.6,
                              child: Image.asset(
                                flower.lockedImageUrl ?? flower.imageUrl ?? '',
                                width: 200.w,
                                height: 200.h,
                                fit: BoxFit.contain,
                              ),
                            ),
                          )
                        : Image.asset(
                            flower.imageUrl ?? '',
                            width: 200.w,
                            height: 200.h,
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
                SizedBox(height: 32.h),
                // Question
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryGreen.withOpacity(0.15),
                        AppTheme.accentPink.withOpacity(0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppTheme.primaryGreen.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('💭', style: TextStyle(fontSize: 24.sp)),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'Question',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppTheme.primaryGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        gratitude.question ?? '',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textDark,
                          fontSize: 18.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                // Entry
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceWhite,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppTheme.accentPink.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentPink.withOpacity(0.1),
                        blurRadius: 12.r,
                        spreadRadius: 2.r,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('✨', style: TextStyle(fontSize: 24.sp)),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'My Answer',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppTheme.textDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        gratitude.entry ?? '',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textDark,
                          fontSize: 18.sp,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                // Date
                Center(
                  child: Text(
                    DateFormat('MMMM dd, yyyy').format(
                      gratitude.createdAt!.toDate(),
                    ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textMedium,
                    ),
                  ),
                ),
                SizedBox(height: 32.h),
                // Flower Info Card
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.accentPurple.withOpacity(0.2),
                        AppTheme.accentPink.withOpacity(0.15),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppTheme.accentPurple.withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentPurple.withOpacity(0.2),
                        blurRadius: 12.r,
                        spreadRadius: 2.r,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('🌺', style: TextStyle(fontSize: 28.sp)),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'About ${flower.name}',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppTheme.textDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        flower.description ?? '',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.textMedium,
                          fontSize: 18.sp,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
