import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/views/screens/gratitude_detail_screen.dart';
import 'package:gratitude_garden/views/widgets/flower_avatar.dart';
import 'package:intl/intl.dart';

class GratitudeCard extends StatelessWidget {
  const GratitudeCard({super.key, required this.gratitude});

  final GratitudeEntryModel gratitude;
  @override
  Widget build(BuildContext context) {
    FlowerModel flower = FlowerController.allFlowers.firstWhere(
      (x) => x.name == gratitude.attachedFlower,
    );
    return GestureDetector(
      onTap: () => Get.to(() => GratitudeDetailScreen(gratitude: gratitude)),
      child: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            FlowerAvatar(flower: flower),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                gratitude.entry ?? '',
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 10.w),
            Text(
              DateFormat('MMMM dd, yyyy').format(gratitude.createdAt!.toDate()),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
