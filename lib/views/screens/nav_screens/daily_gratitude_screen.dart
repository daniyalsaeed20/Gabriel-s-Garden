import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';

class DailyGratitudeScreen extends StatelessWidget {
  const DailyGratitudeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: CustomAppBar(title: 'Daily Gratitude'),
      ),
      body: Padding(padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16.r),
            ),
            padding: EdgeInsets.all(16.r),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      'What are you grateful for today?',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ],
                ),
                    Text(
                      'Reflect on this thought today',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
              ],
            ),
          ),
          Text('Daily Gratitude Screen'),
        ],
      ),
      ),
    );
  }
}
