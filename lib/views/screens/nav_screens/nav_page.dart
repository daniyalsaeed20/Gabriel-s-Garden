import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/nav_controller.dart';
import 'package:gratitude_garden/controllers/shared_garden_controller.dart';
import 'package:gratitude_garden/views/screens/nav_screens/daily_gratitude_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/garden_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/profile_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/shared_garden_screen.dart';
import 'package:gratitude_garden/views/screens/nav_screens/referral_screen.dart';
import 'dart:async';
import 'package:app_links/app_links.dart';

class NavPage extends StatefulWidget {
  const NavPage({super.key});

  @override
  State<NavPage> createState() => _NavPageState();
}

class _NavPageState extends State<NavPage> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    try {
      // ✅ Handle initial link (if the app was opened from a link)
      final Uri? initialLink = await _appLinks.getInitialLink();
      if (initialLink != null &&
          initialLink.queryParameters.containsKey('code')) {
        final code = initialLink.queryParameters['code'];
        if (code != null) {
          SharedGardenController.joinGarden(code);
        }
      }

      // ✅ Listen for new incoming links (when the app is already running)
      _linkSub = _appLinks.uriLinkStream.listen((Uri uri) {
        if (uri.queryParameters.containsKey('code')) {
          final code = uri.queryParameters['code'];
          if (code != null) {
            SharedGardenController.joinGarden(code);
          }
        }
      });
    } catch (e) {
      debugPrint('Error handling deep link: $e');
    }
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  Widget _buildCurrentScreen(int index) {
    switch (index) {
      case 0:
        return ProfileScreen(key: const ValueKey('profile'));
      case 1:
        return DailyGratitudeScreen(
          key: const ValueKey('daily_gratitude'),
          gardenId: Get.find<AuthController>().userModel?.myGardenId ?? '',
        );
      case 2:
        return GardenScreen(
          key: const ValueKey('garden'),
          gardenId: Get.find<AuthController>().userModel?.myGardenId ?? '',
        );
      case 3:
        return SharedGardenScreen(key: const ValueKey('shared_garden'));
      case 4:
        return ReferralScreen(key: const ValueKey('referral'));
      default:
        return DailyGratitudeScreen(
          key: const ValueKey('daily_gratitude'),
          gardenId: Get.find<AuthController>().userModel?.myGardenId ?? '',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NavController>(
      init: Get.put(NavController()),
      builder: (navController) {
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(0.1, 0.0),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                  child: child,
                ),
              );
            },
            child: _buildCurrentScreen(navController.tabIndex),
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
              BottomNavigationBarItem(icon: Icon(Icons.eco), label: 'Garden'),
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
      },
    );
  }
}
