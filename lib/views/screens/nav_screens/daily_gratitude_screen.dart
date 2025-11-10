// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:gratitude_garden/controllers/auth_controller.dart';
// import 'package:gratitude_garden/controllers/flower_controller.dart';
// import 'package:gratitude_garden/controllers/garden_controller.dart';
// import 'package:gratitude_garden/controllers/gratitude_controller.dart';
// import 'package:gratitude_garden/controllers/home_controller.dart';
// import 'package:gratitude_garden/models/garden_model.dart';
// import 'package:gratitude_garden/models/gratitude_entry_model.dart';
// import 'package:gratitude_garden/models/streak_model.dart';
// import 'package:gratitude_garden/services/db_services.dart';
// import 'package:gratitude_garden/utils/app_theme.dart';
// import 'package:gratitude_garden/utils/app_validators.dart';
// import 'package:gratitude_garden/views/widgets/custom_button.dart';
// import 'package:gratitude_garden/views/widgets/custom_text_form_field.dart';
// import 'package:gratitude_garden/views/widgets/flower_selector.dart';

// class GratitudeEntryForm extends StatelessWidget {
//   const GratitudeEntryForm({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final HomeController homeController = Get.put(HomeController());
//   final GardenController gardenController = Get.put(GardenController());
//   final GratitudeController gratitudeController = Get.put(
//     GratitudeController(),
//   );
//   final FlowerController flowerController = Get.put(FlowerController());
//   final AuthController authController = Get.find<AuthController>();

//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();


//    Future<void> _submitGratitude() async {
//     if (!_formKey.currentState!.validate()) return;

//     final gardenId = authController.userModel?.myGardenId ?? '';
//     if (gardenId.isEmpty) {
//       Get.snackbar(
//         'Error',
//         'Please set up your garden first!',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//       return;
//     }

//     final selectedFlower = flowerController.selectedFlower;

//     // Generate position for the new flower
//     final screenSize = MediaQuery.of(context).size;
//     final position = gardenController.generateFlowerPosition(
//       screenSize.width,
//       screenSize.height,
//     );

//     try {
//       gratitudeController.isLoading = true;
//       gratitudeController.update();

//       final entry = GratitudeEntryModel(
//         question: gratitudeController.todayQuestion,
//         entry: gratitudeController.gratitudeEntryTextController.text.trim(),
//         userId: authController.userModel?.uid,
//         attachedFlower: selectedFlower.name,
//         positionX: position['x'],
//         positionY: position['y'],
//       );

//       final results = await Future.wait([
//         _setLastGratitudeEntry(gardenId),
//         DbServices.hasTodayStreak(entry.userId ?? ''),
//       ]);

//       final bool hasTodayStreak = results[1] as bool;

//       await Future.wait([
//         DbServices.addGratitudeEntry(gardenId: gardenId, entry: entry),
//         if (results[0] != null)
//           DbServices.updateGardenLastEntry(
//             gardenId: gardenId,
//             garden: results[0] as GardenModel,
//           ),
//         if (!hasTodayStreak)
//           DbServices.addStreak(StreakModel(userId: entry.userId)),
//       ]);

//       // Add entry to local list
//       gardenController.addGratitudeEntry(entry);

//       // Clear form and get new question
//       gratitudeController.gratitudeEntryTextController.clear();
//       gratitudeController.getNewQuestionAfterAnswer();

//       // Close form
//       homeController.setGratitudeForm(false);
//       gratitudeController.isLoading = false;
//       gratitudeController.update();

//       // Show success and check for flower unlock
//       if (!hasTodayStreak) {
//         // Get new streak count
//         final streakData = await getStreakData(entry.userId ?? '');
//         final newStreakCount = streakData.$1;
//         homeController.openStreakView(newStreakCount);
//       } else {
//         Get.snackbar(
//           '🌟 Success!',
//           'Your gratitude flower has been planted! 🌸',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: AppTheme.primaryGreen.withOpacity(0.9),
//           colorText: Colors.white,
//           borderRadius: 20.r,
//           duration: const Duration(seconds: 2),
//         );
//       }
//     } catch (e) {
//       gratitudeController.isLoading = false;
//       gratitudeController.update();
//       Get.snackbar(
//         'Error',
//         'Failed to submit gratitude entry: $e',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     }
//   }

//     return Container(
//       color: AppTheme.textDark.withOpacity(0.6),
//       height: double.infinity,
//       child: SafeArea(
//         child: Stack(
//           children: [
//             // Full screen scrollable form content
//             SingleChildScrollView(
//               padding: EdgeInsets.all(20.w),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Spacer for cross button
//                     SizedBox(height: 60.h),
//                     // Question section
//                     Row(
//                       children: [
//                         Container(
//                           padding: EdgeInsets.all(12.r),
//                           decoration: BoxDecoration(
//                             color: AppTheme.surfaceWhite.withOpacity(0.3),
//                             shape: BoxShape.circle,
//                           ),
//                           child: Text('💭', style: TextStyle(fontSize: 32.sp)),
//                         ),
//                         SizedBox(width: 16.w),
//                         Expanded(
//                           child: Text(
//                             'Today\'s Question',
//                             style: Theme.of(context).textTheme.headlineSmall
//                                 ?.copyWith(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 20.h),
//                     GetBuilder<GratitudeController>(
//                       builder: (controller) {
//                         return Text(
//                           controller.todayQuestion,

//                           style: Theme.of(context).textTheme.bodyLarge
//                               ?.copyWith(
//                                 color: Colors.white,
//                                 fontSize: 20.sp,
//                                 letterSpacing: 0.5,
//                                 height: 1.5,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                         );
//                       },
//                     ),
//                     SizedBox(height: 24.h),

//                     CustomTextFormField(
//                       controller:
//                           gratitudeController.gratitudeEntryTextController,
//                       validator: (value) =>
//                           AppValidators.validateNotEmpty(value, 'Entry'),
//                       hintText: 'Type your answer here... 🌟',
//                       minLines: 4,
//                       fillColor: AppTheme.surfaceWhite,
//                       borderColor: AppTheme.surfaceWhite,
//                     ),
//                     SizedBox(height: 24.h),
//                     // Flower selector
//                     GetBuilder<FlowerController>(
//                       builder: (flowerController) {
//                         return FlowerSelector(
//                           onFlowerSelected: (flower) {
//                             flowerController.selectFlower(flower);
//                           },
//                           selectedFlower: flowerController.selectedFlower,
//                         );
//                       },
//                     ),
//                     SizedBox(height: 24.h),
//                     // Submit button
//                     GetBuilder<GratitudeController>(
//                       builder: (controller) {
//                         return CustomButton(
//                           buttonText: 'Plant My Flower',
//                           isLoading: controller.isLoading,
//                           onTap: _submitGratitude,
//                           buttonColor: AppTheme.accentPurple,
//                         );
//                       },
//                     ),
//                     SizedBox(height: 20.h),
//                   ],
//                 ),
//               ),
//             ),
//             // Prominent cross button on top
//             Positioned(
//               top: 16.h,
//               right: 20.w,
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: AppTheme.surfaceWhite,
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.3),
//                       blurRadius: 12.r,
//                       spreadRadius: 2.r,
//                     ),
//                   ],
//                 ),
//                 child: IconButton(
//                   icon: Icon(
//                     Icons.close,
//                     size: 32.r,
//                     color: AppTheme.accentBlue,
//                   ),
//                   onPressed: () => homeController.setGratitudeForm(false),
//                   padding: EdgeInsets.all(12.r),
//                   constraints: BoxConstraints(minWidth: 56.w, minHeight: 56.h),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );

//   }
// }