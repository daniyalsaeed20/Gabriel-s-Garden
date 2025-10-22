import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';

class SharedGardenOverviewCard extends StatelessWidget {
  const SharedGardenOverviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.07),
        borderRadius: BorderRadius.circular(16.r),
      ),
      padding: EdgeInsets.all(24.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shared Garden Overview',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          SizedBox(height: 5.h),
          Text(
            'see how your shared garden is blooming!',
            style: Theme.of(context).textTheme.labelMedium,
          ),

          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Flowers:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text('124', style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'All Participants:',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text('5', style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
          SizedBox(height: 16.h),
          CustomButton(buttonText: 'Invite a Freind',
          borderedButtonColor: Theme.of(context).colorScheme.primary,
          isDense: true,
          ),
        ],
      ),
    );
  }
}
