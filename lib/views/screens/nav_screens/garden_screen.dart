import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:gratitude_garden/views/widgets/gratitude_card.dart';
import 'package:paginate_firestore_plus/paginate_firestore.dart';

class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key, required this.gardenId, this.ownerName});
  final String gardenId;
  final String? ownerName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Opacity(
            opacity: 0.2,
            child: Image.asset(
              AppImages.skyWhite,
              height: double.infinity,
              width: double.infinity,
              fit: BoxFit.fill,
            ),
          ),
          Image.asset(
            AppImages.garden,
            width: double.infinity,
            fit: BoxFit.fitWidth,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ownerName != null) ...{
                  CustomAppBar(title: '$ownerName\'s Garden'),
                  Divider(color: Theme.of(context).colorScheme.outline),
                },
                if (ownerName == null) SizedBox(height: 60.h),
                Expanded(
                  child: PaginateFirestore(
                    itemBuilderType: PaginateBuilderType.gridView,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    ),
                    itemsPerPage: 10,
                    isLive: true,

                    query: DbServices.gratitudeEntriesQuery(gardenId: gardenId),
                    itemBuilder: (context, snapshot, index) {
                      final GratitudeEntryModel entry =
                          GratitudeEntryModel.fromDocumentSnapshot(
                            snapshot[index],
                          );
                      return FutureBuilder(
                        future: DbServices.getUserData(entry.userId ?? ''),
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
                          return GratitudeCard(
                            gratitude: entry,
                            userModel: asyncSnapshot.data!,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
