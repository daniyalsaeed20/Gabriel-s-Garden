import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:gratitude_garden/views/widgets/friend_garden_card.dart';
import 'package:gratitude_garden/views/widgets/shared_garden_overview_card.dart';
import 'package:gratitude_garden/views/widgets/user_avatar_circle.dart';

class SharedGardenScreen extends StatelessWidget {
  const SharedGardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ------------------------- AppBar ------------------------
              CustomAppBar(title: 'Shared Garden'),
              Divider(color: Theme.of(context).colorScheme.outline),

              // ------------------------- Shared Garden Overview ------------------------
              SharedGardenOverviewCard(),
              SizedBox(height: 10.h),

              // ------------------------- Your Turn to Cultivate ------------------------
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).colorScheme.primary.withOpacity(0.07),
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                padding: EdgeInsets.all(10.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Turn to Cultivate',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        UserAvatar(radius: 15.r),
                        SizedBox(width: 5.w),

                        Text(
                          'Anya\'s Garden',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'It\'s your moment to add gratitude to the shared garden. What are you thankful for today?',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    SizedBox(height: 16.h),
                    CustomButton(buttonText: 'Add Your Entry', isDense: true),
                  ],
                ),
              ),
              SizedBox(height: 10.h),

              // ------------------------- Friend\'s Gardens ------------------------
              FutureBuilder(
                future: DbServices.getFriendsGardens(userId: FirebaseAuth.instance.currentUser?.uid??''),
                builder: (context, asyncSnapshot) {
                  if(asyncSnapshot.connectionState == ConnectionState.waiting){
                    return Center(child: CircularProgressIndicator());
                  }
                  if(!asyncSnapshot.hasData){
                    return SizedBox.shrink();
                  }
                  if((asyncSnapshot.data??[]).isEmpty){
                    return SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ' Friend\'s Gardens',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      SizedBox(height: 5.h),
                      SizedBox(
                        height: 200.h,
                        child: ListView.builder(
                          itemCount: asyncSnapshot.data!.length,
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return FriendGardenCard(asyncSnapshot.data![index]);
                          },
                        ),
                      ),
                    ],
                  );
                }
              ),
            ],
          ),
        ),
      ),
    );
  }
}
