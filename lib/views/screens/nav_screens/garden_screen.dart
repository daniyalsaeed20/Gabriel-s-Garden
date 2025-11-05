import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:gratitude_garden/views/widgets/gratitude_card.dart';
import 'package:gratitude_garden/views/widgets/skeleton_loader.dart';
import 'package:gratitude_garden/views/widgets/empty_state_widget.dart';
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
          // Background sky image with opacity
          Positioned.fill(
            child: Opacity(
              opacity: 0.2,
              child: Image.asset(
                AppImages.skyWhite,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: Colors.white);
                },
              ),
            ),
          ),
          // Garden foreground image
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              AppImages.garden,
              width: double.infinity,
              fit: BoxFit.fitWidth,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox.shrink();
              },
            ),
          ),
          // Content overlay
          SafeArea(
            child: Padding(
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
                    child: gardenId.isEmpty
                        ? EmptyStateWidget(
                            icon: Icons.eco,
                            title: 'No Garden Yet',
                            message: 'Please set up your garden first! 🌸',
                          )
                        : StreamBuilder(
                            stream: DbServices.gratitudeEntriesQuery(
                              gardenId: gardenId,
                            ).limit(1).snapshots(),
                            builder: (context, snapshot) {
                              // Handle errors first
                              if (snapshot.hasError) {
                                debugPrint(
                                  'Garden screen error: ${snapshot.error}',
                                );
                                return EmptyStateWidget(
                                  icon: Icons.error_outline,
                                  title: 'Oops! Something went wrong',
                                  message:
                                      'Unable to load your garden. Please try again later. 🌸',
                                );
                              }

                              // Show loading state
                              if (snapshot.connectionState ==
                                      ConnectionState.waiting ||
                                  snapshot.connectionState ==
                                      ConnectionState.none) {
                                return const SkeletonGrid(
                                  itemCount: 4,
                                  crossAxisCount: 2,
                                );
                              }

                              // Handle no data or empty data
                              if (!snapshot.hasData ||
                                  snapshot.data == null ||
                                  snapshot.data!.docs.isEmpty) {
                                return EmptyStateWidget(
                                  icon: Icons.eco,
                                  title: 'Your Garden is Waiting! 🌱',
                                  message: ownerName != null
                                      ? 'No gratitude entries yet. Encourage them to share what they\'re grateful for! 🌸'
                                      : 'Your first gratitude entry will plant a beautiful flower here! Start by sharing what you\'re grateful for today.',
                                );
                              }

                              return PaginateFirestore(
                                itemBuilderType: PaginateBuilderType.gridView,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                    ),
                                itemsPerPage: 10,
                                isLive: true,
                                query: DbServices.gratitudeEntriesQuery(
                                  gardenId: gardenId,
                                ),
                                itemBuilder: (context, snapshot, index) {
                                  final GratitudeEntryModel entry =
                                      GratitudeEntryModel.fromDocumentSnapshot(
                                        snapshot[index],
                                      );
                                  return FutureBuilder(
                                    future: DbServices.getUserData(
                                      entry.userId ?? '',
                                    ),
                                    builder: (context, asyncSnapshot) {
                                      if (asyncSnapshot.connectionState ==
                                          ConnectionState.waiting) {
                                        return const SkeletonCard();
                                      }
                                      if (!asyncSnapshot.hasData) {
                                        return const SkeletonCard();
                                      }
                                      if (asyncSnapshot.data == null) {
                                        return const SkeletonCard();
                                      }
                                      return GratitudeCard(
                                        gratitude: entry,
                                        userModel: asyncSnapshot.data!,
                                        index: index,
                                      );
                                    },
                                  );
                                },
                              );
                            },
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
