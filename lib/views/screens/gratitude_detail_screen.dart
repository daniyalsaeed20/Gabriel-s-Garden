import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:intl/intl.dart';

class GratitudeDetailScreen extends StatelessWidget {
  const GratitudeDetailScreen({super.key, required this.gratitude});

  final GratitudeEntryModel gratitude;

  @override
  Widget build(BuildContext context) {
    final FlowerModel flower = FlowerController.allFlowers.firstWhere(
      (x) => x.name == gratitude.attachedFlower,
    );
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(title: ''),
      body: Stack(
        alignment: Alignment.topCenter,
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
          Align(
            alignment: Alignment.bottomCenter,
            child: Opacity(
              opacity: 1,
              child: Image.asset(
                AppImages.garden,
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.all(16.r),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 0.h),
                    child: Opacity(
                      opacity: 0.9,
                      child: Image.asset(
                        flower.imageUrl!,
                        width: double.infinity,
                      ),
                    ),
                  ),
                  Text(
                    gratitude.entry ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                    child: Divider(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  Text(
                    DateFormat(
                      'MMMM dd, yyyy  hh:mm:ss a',
                    ).format(gratitude.createdAt!.toDate()),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  SizedBox(height: 30.h),

                  Card(
                    color: Theme.of(context).colorScheme.secondary,
                    child: Padding(
                      padding: EdgeInsets.all(10.r),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'About the flower: ${flower.name}',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          SizedBox(height: 10.h),
                          Text(
                            flower.description ?? '',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ],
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
