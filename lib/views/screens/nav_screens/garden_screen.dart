import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:gratitude_garden/views/widgets/gratitude_card.dart';

class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key,  this.gardenId});
  final String? gardenId;

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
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
                if(ownersName!=null)
                ...{
                 CustomAppBar(title: '$ownersName\'s Garden'),
                          Divider(color: Theme.of(context).colorScheme.outline),
                    }  ,   
                Expanded(
                  child: 
                  // FutureBuilder(
                  //   future: DbServices.getMyGarden(
                  //     FirebaseAuth.instance.currentUser!.uid,
                  //   ),
                  //   builder: (context, asyncSnapshot) {
                  //     if (asyncSnapshot.hasData) {
                  //       final GardenModel garden = asyncSnapshot.data!;
                  //       return 
                        FirestoreListView(
                          query: DbServices.gratitudeEntriesQuery(
                            gardenId: authController.userModel?.myGardenId??'',
                          ),
                          itemBuilder: (context, snapshot) {
                            final GratitudeEntryModel entry =
                                GratitudeEntryModel.fromDocumentSnapshot(
                                  snapshot,
                                );
                            return GratitudeCard(gratitude: entry);
                          },
                        )
                  //       ;
                  //     }
                  //     return Center(child: CircularProgressIndicator());
                  //   },
                  // ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
