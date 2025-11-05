import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/models/garden_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/views/screens/nav_screens/garden_screen.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:gratitude_garden/views/widgets/friend_garden_card.dart';
import 'package:gratitude_garden/views/widgets/shared_garden_overview_card.dart';
import 'package:gratitude_garden/views/widgets/your_turn_card.dart';
import 'package:gratitude_garden/views/widgets/skeleton_loader.dart';
import 'package:gratitude_garden/views/widgets/empty_state_widget.dart';

class SharedGardenScreen extends StatelessWidget {
  SharedGardenScreen({super.key});

  final authcotroller = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ------------------------- AppBar ------------------------
            CustomAppBar(title: 'Shared Garden'),
            Divider(color: Theme.of(context).colorScheme.outline),

            // ------------------------- ---------------------- ------------------------
            Expanded(
              child: FutureBuilder(
                future: DbServices.getMySharedGardens(
                  userId: authcotroller.userModel?.uid ?? '',
                ),
                builder: (context, asyncSnapshot) {
                  if (asyncSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 20.h),
                          // Overview card skeleton
                          SkeletonLoader(
                            width: double.infinity,
                            height: 120.h,
                            borderRadius: BorderRadius.circular(16.r),
                            margin: EdgeInsets.only(bottom: 16.h),
                          ),
                          // Your turn cards skeleton
                          SkeletonList(
                            itemCount: 2,
                            itemHeight: 100,
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                    );
                  }
                  if (!asyncSnapshot.hasData) {
                    return EmptyStateWidget(
                      icon: Icons.people_outline,
                      title: 'No Shared Gardens Yet',
                      message:
                          'Start sharing your gratitude garden with friends and family to see them here! 🌸',
                    );
                  }
                  if ((asyncSnapshot.data ?? []).isEmpty) {
                    return EmptyStateWidget(
                      icon: Icons.people_outline,
                      title: 'No Shared Gardens Yet',
                      message:
                          'Start sharing your gratitude garden with friends and family to see them here! 🌸',
                    );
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
                      (e) => e.ownerId != (authcotroller.userModel?.uid ?? ''),
                    ),
                  ];
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ------------------------- Shared Garden Overview ------------------------
                        if (myGarden != null)
                          SharedGardenOverviewCard(myGarden),
                        // ------------------------- Your Turn to Cultivate ------------------------
                        ListView.separated(
                          itemCount: myTurnGardens.length,
                          shrinkWrap: true,
                          primary: false,
                          physics: NeverScrollableScrollPhysics(),
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            final garden = myTurnGardens[index];
                            return FutureBuilder(
                              future: DbServices.getUserData(
                                garden.ownerId ?? '',
                              ),
                              builder: (context, asyncSnapshot) {
                                if (asyncSnapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return SizedBox.shrink();
                                }
                                if (!asyncSnapshot.hasData) {
                                  return SizedBox.shrink();
                                }
                                if (asyncSnapshot.data == null) {
                                  return SizedBox.shrink();
                                }
                                return YourTurnCard(
                                  garden: garden,
                                  owner: asyncSnapshot.data!,
                                );
                              },
                            );
                          },
                        ),
                        SizedBox(height: 10.h),
                        // ------------------------- Friend\'s Gardens ------------------------
                        if (friendsGardens.isNotEmpty) ...{
                          Text(
                            ' Friend\'s Gardens',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          SizedBox(height: 5.h),
                          SizedBox(
                            height: 200.h,
                            child: ListView.builder(
                              itemCount: friendsGardens.length,
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                final garden = friendsGardens[index];
                                return FutureBuilder(
                                  future: DbServices.getUserData(
                                    garden.ownerId ?? '',
                                  ),
                                  builder: (context, asyncSnapshot) {
                                    if (asyncSnapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return SizedBox.shrink();
                                    }
                                    if (!asyncSnapshot.hasData) {
                                      return SizedBox.shrink();
                                    }
                                    if (asyncSnapshot.data == null) {
                                      return SizedBox.shrink();
                                    }

                                    return GestureDetector(
                                      onTap: () => Get.to(
                                        () => GardenScreen(
                                          gardenId: garden.id ?? '',
                                          ownerName:
                                              asyncSnapshot.data?.displayName,
                                        ),
                                      ),
                                      child: FriendGardenCard(
                                        garden: garden,
                                        owner: asyncSnapshot.data!,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        },
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
