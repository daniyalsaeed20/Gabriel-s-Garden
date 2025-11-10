import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/home_controller.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/views/widgets/friend_garden_card.dart';
import 'package:gratitude_garden/views/widgets/shared_garden_overview_card.dart';
import 'package:gratitude_garden/views/widgets/your_turn_card.dart';
import 'package:gratitude_garden/views/widgets/skeleton_loader.dart';

class SharedGardenScreen extends StatefulWidget {
  const SharedGardenScreen({super.key});

  @override
  State<SharedGardenScreen> createState() => _SharedGardenScreenState();
}

class _SharedGardenScreenState extends State<SharedGardenScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final authcotroller = Get.find<AuthController>();
  final homeController = Get.find<HomeController>();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
          ),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      child: SafeArea(
        child: Stack(
          children: [
            // Content with animation
            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Spacer for cross button
                      SizedBox(height: 60.h),
                      // Header section with background card
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.r),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceWhite.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '🤝',
                              style: TextStyle(fontSize: 32.sp),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Text(
                              'Shared Gardens',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 24.sp,
                                    letterSpacing: 0.5,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      // Main content
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 600),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position:
                                  Tween<Offset>(
                                    begin: const Offset(0, 0.05),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  ),
                              child: child,
                            ),
                          );
                        },
                        child: FutureBuilder(
                          key: ValueKey('future_builder'),
                          future: DbServices.getMySharedGardens(
                            userId: authcotroller.userModel?.uid ?? '',
                          ),
                          builder: (context, asyncSnapshot) {
                            if (asyncSnapshot.connectionState ==
                                ConnectionState.waiting) {
                              return TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration: const Duration(milliseconds: 800),
                                curve: Curves.easeOut,
                                builder: (context, value, child) {
                                  return Opacity(
                                    opacity: value,
                                    child: Transform.translate(
                                      offset: Offset(0, 10 * (1 - value)),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Overview card skeleton
                                          SkeletonLoader(
                                            width: double.infinity,
                                            height: 120.h,
                                            borderRadius: BorderRadius.circular(
                                              16.r,
                                            ),
                                            margin: EdgeInsets.only(
                                              bottom: 16.h,
                                            ),
                                          ),
                                          // Your turn cards skeleton
                                          SkeletonList(
                                            itemCount: 2,
                                            itemHeight: 100,
                                            padding: EdgeInsets.zero,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            }
                            if (!asyncSnapshot.hasData) {
                              return _buildEmptyState(context);
                            }
                            if ((asyncSnapshot.data ?? []).isEmpty) {
                              return _buildEmptyState(context);
                            }
                            final GardenModel? myGarden = asyncSnapshot.data!
                                .firstWhereOrNull(
                                  (e) =>
                                      e.gratitudeTurn ==
                                      (authcotroller.userModel?.uid ?? ''),
                                );
                            final List<GardenModel> myTurnGardens = [
                              ...asyncSnapshot.data!.where(
                                (e) =>
                                    e.gratitudeTurn ==
                                    (authcotroller.userModel?.uid ?? ''),
                              ),
                            ];
                            final List<GardenModel> friendsGardens = [
                              ...asyncSnapshot.data!.where(
                                (e) =>
                                    e.ownerId !=
                                    (authcotroller.userModel?.uid ?? ''),
                              ),
                            ];
                            return _buildContent(
                              context,
                              myGarden,
                              myTurnGardens,
                              friendsGardens,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Cross button at top right
            Positioned(
              top: 20.h,
              right: 20.w,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: GestureDetector(
                  onTap: () => homeController.toggleShowSharedGarden(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 12.r,
                          spreadRadius: 2.r,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(12.r),
                    child: Icon(
                      Icons.close,
                      color: AppTheme.secondaryOrange,
                      size: 28.r,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: Container(
              padding: EdgeInsets.all(32.r),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: Text('🤝', style: TextStyle(fontSize: 80.sp)),
                      );
                    },
                  ),
                  SizedBox(height: 24.h),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOut,
                    builder: (context, textValue, child) {
                      return Opacity(
                        opacity: textValue,
                        child: Transform.translate(
                          offset: Offset(0, 10 * (1 - textValue)),
                          child: Text(
                            'No Shared Gardens Yet',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 24.sp,
                                  letterSpacing: 0.5,
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 16.h),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOut,
                    builder: (context, textValue, child) {
                      return Opacity(
                        opacity: textValue,
                        child: Transform.translate(
                          offset: Offset(0, 10 * (1 - textValue)),
                          child: Text(
                            'Share your garden with friends and family! They can see your flowers and add their own!',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontSize: 20.sp,
                                  letterSpacing: 0.5,
                                  height: 1.5,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    GardenModel? myGarden,
    List<GardenModel> myTurnGardens,
    List<GardenModel> friendsGardens,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 15 * (1 - value)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ------------------------- Shared Garden Overview ------------------------
                if (myGarden != null) ...[
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    builder: (context, cardValue, child) {
                      return Opacity(
                        opacity: cardValue,
                        child: Transform.translate(
                          offset: Offset(0, 15 * (1 - cardValue)),
                          child: SharedGardenOverviewCard(myGarden),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 20.h),
                ],
                // ------------------------- Your Turn to Cultivate ------------------------
                ...myTurnGardens.asMap().entries.map((entry) {
                  final index = entry.key;
                  final garden = entry.value;
                  if (garden.ownerId == (authcotroller.userModel?.uid ?? '') ||
                      garden.participantsList?.length == 1) {
                    return const SizedBox.shrink();
                  }

                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 600 + (index * 150)),
                    curve: Curves.easeOut,
                    builder: (context, cardValue, child) {
                      return Opacity(
                        opacity: cardValue,
                        child: Transform.translate(
                          offset: Offset(0, 15 * (1 - cardValue)),
                          child: FutureBuilder(
                            future: DbServices.getUserData(
                              garden.ownerId ?? '',
                            ),
                            builder: (context, asyncSnapshot) {
                              if (asyncSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const SizedBox.shrink();
                              }
                              if (!asyncSnapshot.hasData) {
                                return const SizedBox.shrink();
                              }
                              if (asyncSnapshot.data == null) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: EdgeInsets.only(bottom: 10.h),
                                child: YourTurnCard(
                                  garden: garden,
                                  owner: asyncSnapshot.data!,
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
                SizedBox(height: 10.h),
                // ------------------------- Friend's Gardens ------------------------
                if (friendsGardens.isNotEmpty) ...[
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(
                      milliseconds: 700 + (myTurnGardens.length * 150),
                    ),
                    curve: Curves.easeOut,
                    builder: (context, titleValue, child) {
                      return Opacity(
                        opacity: titleValue,
                        child: Transform.translate(
                          offset: Offset(0, 15 * (1 - titleValue)),
                          child: Text(
                            'My Friends\' Gardens',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 22.sp,
                                  letterSpacing: 0.5,
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 20.h),
                  SizedBox(
                    height: 200.h,
                    child: ListView.builder(
                      itemCount: friendsGardens.length,
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final garden = friendsGardens[index];
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: Duration(
                            milliseconds:
                                800 +
                                (myTurnGardens.length * 150) +
                                (index * 150),
                          ),
                          curve: Curves.easeOut,
                          builder: (context, cardValue, child) {
                            return Opacity(
                              opacity: cardValue,
                              child: Transform.scale(
                                scale: 0.9 + (0.1 * cardValue),
                                child: Transform.translate(
                                  offset: Offset(0, 10 * (1 - cardValue)),
                                  child: FutureBuilder(
                                    future: DbServices.getUserData(
                                      garden.ownerId ?? '',
                                    ),
                                    builder: (context, asyncSnapshot) {
                                      if (asyncSnapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const SizedBox.shrink();
                                      }
                                      if (!asyncSnapshot.hasData) {
                                        return const SizedBox.shrink();
                                      }
                                      if (asyncSnapshot.data == null) {
                                        return const SizedBox.shrink();
                                      }

                                      return Padding(
                                        padding: EdgeInsets.only(right: 12.w),
                                        child: GestureDetector(
                                          onTap: () => homeController
                                              .toggleFriendGardenViewMode(
                                                garden.id,
                                              ),
                                          child: FriendGardenCard(
                                            garden: garden,
                                            owner: asyncSnapshot.data!,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
