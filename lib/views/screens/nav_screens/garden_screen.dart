import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_ui_firestore/firebase_ui_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gratitude_garden/models/gratitude_entry_model.dart';
import 'package:gratitude_garden/services/db_services.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/widgets/gratitude_card.dart';

class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key});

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
                Expanded(
                  child: FirestoreListView(
                    query: DbServices.userGratitudeEntriesQuery(
                      FirebaseAuth.instance.currentUser!.uid,
                    ),
                    itemBuilder: (context, snapshot) {
                      final GratitudeEntryModel entry =
                          GratitudeEntryModel.fromDocumentSnapshot(snapshot);
                      return GratitudeCard(gratitude:entry);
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

