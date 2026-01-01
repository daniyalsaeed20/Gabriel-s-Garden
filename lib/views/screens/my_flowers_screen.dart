import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/controllers/home_controller.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_theme.dart';
import 'package:gratitude_garden/views/widgets/flower_avatar.dart';

class MyFlowersScreen extends StatelessWidget {
  const MyFlowersScreen({super.key, required this.streak});
  final int
  streak; // Keep for backward compatibility, but we'll use totalEntries instead
  @override
  Widget build(BuildContext context) {
    final flowerController = Get.find<FlowerController>();
    final authController = Get.find<AuthController>();
    final user = authController.userModel;

    final unlockedIds = user?.unlockedFlowers ?? [];

    final totalFlowers = FlowerController.allFlowers.length;
    final unlockedCount = unlockedIds.length;
    final progress = unlockedCount / totalFlowers;

    // Get next unlock threshold based on gratitude count
    final userGardenId = user?.myGardenId;
    return FutureBuilder<int>(
      future: userGardenId != null
          ? DbServices.getGarden(
              gardenId: userGardenId,
            ).then((garden) => garden?.totalEntries ?? 0)
          : Future.value(0),
      builder: (context, snapshot) {
        final totalGratitudes = snapshot.data ?? 0;

        // Find next unlock threshold
        final nextThreshold = flowerController.gratitudeUnlockThresholds
            .firstWhere(
              (threshold) => threshold > totalGratitudes,
              orElse: () => -1,
            );

        final gratitudesLeft = nextThreshold > 0
            ? (nextThreshold - totalGratitudes).clamp(0, 999)
            : 0;

        return SafeArea(
          child: Stack(
            children: [
              // Full screen scrollable content
              SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Spacer for cross button
                    SizedBox(height: 60.h),
                    // Header section
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceWhite.withOpacity(0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Text('🌸', style: TextStyle(fontSize: 32.sp)),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Text(
                            'My Flowers',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                    // Progress section
                    Text(
                      "You have unlocked $unlockedCount of $totalFlowers flowers",
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 20.sp,
                        letterSpacing: 0.5,
                        height: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50.r),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        minHeight: 8.h,
                      ),
                    ),
                    SizedBox(height: 24.h),
                    // Flower Grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: FlowerController.allFlowers.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 5.h,
                        crossAxisSpacing: 5.w,
                      ),
                      itemBuilder: (context, index) {
                        final flower = FlowerController.allFlowers[index];
                        final isUnlocked = unlockedIds.contains(
                          index.toString(),
                        );
                        final isLocked = !isUnlocked;

                        return _FlowerWithTooltip(
                          flower: flower,
                          isLocked: isLocked,
                          index: index,
                          totalGratitudes: totalGratitudes,
                          flowerController: flowerController,
                        );
                      },
                    ),
                    SizedBox(height: 24.h),
                    // Next Bloom Section - Redesigned
                    if (nextThreshold > 0)
                      _buildNextBloomSection(
                        context: context,
                        nextThreshold: nextThreshold,
                        gratitudesLeft: gratitudesLeft,
                        totalGratitudes: totalGratitudes,
                      ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
              // Prominent cross button on top
              Positioned(
                top: 16.h,
                right: 20.w,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceWhite,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 12.r,
                        spreadRadius: 2.r,
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.close,
                      size: 32.r,
                      color: AppTheme.accentPurple,
                    ),
                    onPressed: () {
                      final homeController = Get.find<HomeController>();
                      homeController.toggleShowMyFlowers();
                    },
                    padding: EdgeInsets.all(12.r),
                    constraints: BoxConstraints(
                      minWidth: 56.w,
                      minHeight: 56.h,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNextBloomSection({
    required BuildContext context,
    required int nextThreshold,
    required int gratitudesLeft,
    required int totalGratitudes,
  }) {
    final progress = (totalGratitudes / nextThreshold).clamp(0.0, 1.0);

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentPurple.withOpacity(0.8),
            AppTheme.primaryGreenLight.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withOpacity(0.4),
            blurRadius: 16.r,
            spreadRadius: 2.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with emoji
          Row(
            children: [
              Text('🌸', style: TextStyle(fontSize: 32.sp)),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Next Flower Blooming Soon!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Description
          Text(
            'Keep sharing gratitude! You need $gratitudesLeft more gratitude${gratitudesLeft == 1 ? '' : 's'} to unlock a new beautiful flower!',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.white,
              fontSize: 18.sp,
              letterSpacing: 0.5,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 20.h),
          // Progress section
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Progress',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Text(
                          '$totalGratitudes / $nextThreshold gratitudes',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50.r),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        minHeight: 10.h,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FlowerWithTooltip extends StatefulWidget {
  final flower;
  final bool isLocked;
  final int index;
  final int totalGratitudes;
  final FlowerController flowerController;

  const _FlowerWithTooltip({
    required this.flower,
    required this.isLocked,
    required this.index,
    required this.totalGratitudes,
    required this.flowerController,
  });

  @override
  State<_FlowerWithTooltip> createState() => _FlowerWithTooltipState();
}

class _FlowerWithTooltipState extends State<_FlowerWithTooltip> {
  OverlayEntry? _overlayEntry;
  bool _showTooltip = false;

  // Static list to track all open tooltips
  static final List<_FlowerWithTooltipState> _openTooltips = [];

  String _getTooltipMessage() {
    if (widget.isLocked) {
      // Find the unlock threshold for this flower index
      if (widget.index <
          widget.flowerController.gratitudeUnlockThresholds.length) {
        final unlockThreshold =
            widget.flowerController.gratitudeUnlockThresholds[widget.index];
        final gratitudesLeft = (unlockThreshold - widget.totalGratitudes).clamp(
          0,
          999,
        );

        if (gratitudesLeft > 0) {
          return 'Share $gratitudesLeft more gratitude${gratitudesLeft == 1 ? '' : 's'} to unlock this beautiful flower! 🌸';
        } else {
          return 'Keep sharing gratitude! You\'re almost there! 🌟';
        }
      } else {
        return 'Keep sharing gratitude! You might unlock this soon! 🌸';
      }
    } else {
      // Unlocked flower - simple message with details
      final flowerName = widget.flower.name ?? 'Flower';
      final description = widget.flower.description ?? '';
      // Get first sentence of description for kids
      final firstSentence = description.split('.').first.trim();
      if (firstSentence.isNotEmpty) {
        return 'Hey, it\'s a $flowerName!\n\n$firstSentence.';
      } else {
        return 'Hey, it\'s a $flowerName!';
      }
    }
  }

  void _showTooltipOverlay() {
    if (_showTooltip) return;

    // Close all other open tooltips first
    for (var tooltip in List<_FlowerWithTooltipState>.from(_openTooltips)) {
      if (tooltip != this && tooltip.mounted) {
        tooltip._hideTooltip();
      }
    }

    setState(() {
      _showTooltip = true;
    });

    // Add this tooltip to the open list
    _openTooltips.add(this);

    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    final screenSize = MediaQuery.of(context).size;
    final tooltipWidth = 280.w;
    final tooltipHeight = 200.h; // Approximate height

    // Calculate initial position (centered above the flower)
    var tooltipLeft = offset.dx + (size.width / 2) - (tooltipWidth / 2);
    var tooltipTop = offset.dy - tooltipHeight - 20.h;

    // Constrain to screen bounds horizontally
    final minLeft = 10.w;
    final maxLeft = screenSize.width - tooltipWidth - 10.w;
    tooltipLeft = tooltipLeft.clamp(minLeft, maxLeft);

    // If tooltip would go above screen, show it below the flower instead
    if (tooltipTop < 10.h) {
      tooltipTop = offset.dy + size.height + 20.h;
    }
    // Ensure it doesn't go below screen
    final maxTop = screenSize.height - tooltipHeight - 10.h;
    tooltipTop = tooltipTop.clamp(10.h, maxTop);

    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Full-screen tap detector to close tooltip when tapping outside
          Positioned.fill(
            child: GestureDetector(
              onTap: _hideTooltip,
              behavior: HitTestBehavior.translucent,
              child: Container(color: Colors.transparent),
            ),
          ),
          // Tooltip content
          Positioned(
            left: tooltipLeft,
            top: tooltipTop,
            child: Material(
              color: Colors.transparent,
              child: GestureDetector(
                onTap: () {}, // Prevent closing when tapping on tooltip itself
                child: Container(
                  constraints: BoxConstraints(maxWidth: 280.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 20.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.accentPurple.withOpacity(0.9),
                        AppTheme.accentBlueLight.withOpacity(0.9),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(28.r),
                    // boxShadow: [
                    //   BoxShadow(
                    //     color: AppTheme.primaryGreen.withOpacity(0.4),
                    //     blurRadius: 16.r,
                    //     spreadRadius: 2.r,
                    //     offset: Offset(0, 6.h),
                    //   ),
                    // ],

                    // gradient: LinearGradient(
                    //   colors: widget.isLocked
                    //       ? [
                    //           AppTheme.accentPurple.withOpacity(0.95),
                    //           AppTheme.accentPink.withOpacity(0.95),
                    //         ]
                    //       : [
                    //           AppTheme.primaryGreen.withOpacity(0.95),
                    //           AppTheme.primaryGreenLight.withOpacity(0.95),
                    //         ],
                    //   begin: Alignment.topLeft,
                    //   end: Alignment.bottomRight,
                    // ),
                    // color: AppTheme.primaryGreen,
                    // borderRadius: BorderRadius.circular(24.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 20.r,
                        spreadRadius: 4.r,
                        offset: Offset(0, 8.h),
                      ),
                      BoxShadow(
                        color:
                            (widget.isLocked
                                    ? AppTheme.accentPurple
                                    : AppTheme.primaryGreen)
                                .withOpacity(0.3),
                        blurRadius: 16.r,
                        spreadRadius: 2.r,
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Flower image for unlocked flowers
                      if (!widget.isLocked) ...[
                        Container(
                          // width: 60.w,
                          height: 100.w,
                          // decoration: BoxDecoration(
                          //   color: Colors.white.withOpacity(0.2),
                          //   shape: BoxShape.circle,
                          //   border: Border.all(
                          //     color: Colors.white.withOpacity(0.5),
                          //     width: 3,
                          //   ),
                          //   boxShadow: [
                          //     BoxShadow(
                          //       color: Colors.black.withOpacity(0.2),
                          //       blurRadius: 8.r,
                          //       spreadRadius: 2.r,
                          //     ),
                          //   ],
                          // ),
                          child: widget.flower.imageUrl != null
                              ? Image.asset(
                                  widget.flower.imageUrl!,
                                  fit: BoxFit.fill,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.local_florist,
                                      size: 50.r,
                                      color: Colors.white,
                                    );
                                  },
                                )
                              : Icon(
                                  Icons.local_florist,
                                  size: 50.r,
                                  color: Colors.white,
                                ),
                        ),
                        SizedBox(height: 16.h),
                      ] else ...[
                        // Locked header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('🔒', style: TextStyle(fontSize: 28.sp)),
                            SizedBox(width: 8.w),
                            Text(
                              'Locked!',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 20.sp,
                                    letterSpacing: 0.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 4.r,
                                        offset: Offset(0, 2.h),
                                      ),
                                    ],
                                  ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                      ],
                      // Message - centered and simpler
                      Text(
                        _getTooltipMessage(),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppTheme.surfaceWhite,
                          fontSize: 18.sp,
                          letterSpacing: 0.3,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          // shadows: [
                          //   Shadow(
                          //     color: Colors.black.withOpacity(0.3),
                          //     blurRadius: 3.r,
                          //     offset: Offset(0, 1.h),
                          //   ),
                          // ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _hideTooltip() {
    if (!_showTooltip) return;

    _overlayEntry?.remove();
    _overlayEntry = null;

    // Remove from open tooltips list
    _openTooltips.remove(this);

    if (mounted) {
      setState(() {
        _showTooltip = false;
      });
    }
  }

  @override
  void dispose() {
    _hideTooltip();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showTooltip ? _hideTooltip : _showTooltipOverlay,
      child: FlowerAvatar(
        flower: widget.flower,
        isLocked: widget.isLocked,
        onTap: null,
        isSelected: false,
      ),
    );
  }
}
