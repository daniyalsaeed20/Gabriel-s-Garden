import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/nav_controller.dart';
import 'package:gratitude_garden/views/screens/nav_screens/daily_gratitude_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/garden_screen.dart';

class NavPage extends StatelessWidget {
  const NavPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NavController>(
     init: Get.put( NavController()),
      builder: (navController) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: IndexedStack(
            index: navController.tabIndex,
            children: [
              Center(child: Text('Profile Screen')),
              DailyGratitudeScreen(),
              GardenScreen(),
              Center(child: Text('Shared Screen')),
              Center(child: Text('Refferal Screen')),
            ],
          ),

          bottomNavigationBar: BottomNavigationBar(
            currentIndex: navController.tabIndex,
            onTap: (index) {
              navController.changeTabIndex(index);
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.person),
                label: 'Profile',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_outlined),
                label: 'Daily Gratitude',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.home),
                label: 'Garden',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.share_outlined),
                label: 'Shared',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.gift_alt),
                label: 'Refferal',
              ),
            ],
          ),
          
        );
      }
    );
  }
}
