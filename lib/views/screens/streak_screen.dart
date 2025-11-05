import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/auth_controller.dart';
import 'package:gratitude_garden/controllers/flower_controller.dart';
import 'package:gratitude_garden/controllers/nav_controller.dart';
import 'package:gratitude_garden/views/widgets/custom_app_bar.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StreakPage extends StatefulWidget {
  const StreakPage({Key? key, this.fromProfile = false}) : super(key: key);

  final bool fromProfile;

  @override
  State<StreakPage> createState() => _StreakPageState();
}

class _StreakPageState extends State<StreakPage> {
  int streakCount = 2;
  bool animate = false;

  // Example weekly streak (Mon–Sun)
  List<bool> weekStreak = List.filled(7, false);

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        animate = true;
      });
    });
    initFunction();
  }

  Future<void> initFunction() async {
    final (a, b) = await getStreakData(
      Get.find<AuthController>().userModel?.uid ?? '',
    );
    setState(() {
      streakCount = a;
      weekStreak = [...b];
    });
    if (!widget.fromProfile) {
      final flowerController = Get.put(FlowerController());
      flowerController.checkAndUnlockFlower(streakCount);
    }
  }

  Widget buildWeekBar() {
    final days = ["M", "T", "W", "T", "F", "S", "S"];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(days.length, (index) {
        final active = weekStreak[index];
        return AnimatedOpacity(
          duration: Duration(milliseconds: 500 + (index * 150)),
          opacity: animate ? 1 : 0,
          child: AnimatedScale(
            duration: Duration(milliseconds: 500 + (index * 150)),
            scale: animate ? 1 : 0.5,
            curve: Curves.easeOutBack,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: active
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade200,
                    shape: BoxShape.circle,
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.4),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ]
                        : [],
                  ),
                  child: Icon(
                    Icons.eco,
                    color: active ? Colors.white : Colors.grey,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  days[index],
                  style: const TextStyle(color: Colors.black, fontSize: 16),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: widget.fromProfile ? CustomAppBar(title: 'My Streak') : null,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🌱 Streak Counter
            AnimatedScale(
              scale: animate ? 1.0 : 0.5,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              child: AnimatedOpacity(
                opacity: animate ? 1 : 0,
                duration: const Duration(milliseconds: 600),
                child: Column(
                  children: [
                    Icon(
                      Icons.eco,
                      color: Theme.of(context).colorScheme.primary,
                      size: 80,
                    ), // flower
                    const SizedBox(height: 10),
                    Text(
                      "$streakCount Day Streak",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                        shadows: [
                          Shadow(
                            blurRadius: 10,
                            color: Theme.of(context).colorScheme.primary,
                            offset: Offset(0, 0),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 📅 Weekly Streak Bar
            buildWeekBar(),
            if (!widget.fromProfile) ...[
              SizedBox(height: 100),
              Padding(
                padding: const EdgeInsets.all(16),
                child: CustomButton(
                  buttonText: 'Continue',
                  onTap: () {
                    final isFromSharedPage =
                        Get.put(NavController()).tabIndex == 3;
                    Get.put(NavController()).changeTabIndex(2);
                    if (isFromSharedPage) {
                      Get.put(NavController()).changeTabIndex(3);
                      Get.back();
                    }
                    Get.back();
                  },
                ),
              ),
              SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }
}

Future<(int streakCount, List<bool> weekStreak)> getStreakData(
  String userId,
) async {
  final streaksRef = FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('streak');

  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final startOfWeek = startOfToday.subtract(
    Duration(days: now.weekday - 1),
  ); // Monday

  // --- Fetch last 30 days of streaks (1 query total)
  final lastMonth = startOfToday.subtract(const Duration(days: 30));
  final snapshot = await streaksRef
      .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(lastMonth))
      .orderBy('createdAt', descending: true)
      .get();

  // --- Convert to date set (yyyy-MM-dd for quick lookup)
  final Set<String> streakDates = snapshot.docs.map((doc) {
    final date = (doc['createdAt'] as Timestamp).toDate().toLocal();
    return '${date.year}-${date.month}-${date.day}';
  }).toSet();

  // --- Build week streak (Mon–Sun)
  final weekStreak = List.filled(7, false);
  for (int i = 0; i < 7; i++) {
    final date = startOfWeek.add(Duration(days: i));
    final key = '${date.year}-${date.month}-${date.day}';
    weekStreak[i] = streakDates.contains(key);
  }

  // --- Compute continuous streak up to today
  int continuousStreak = 0;
  DateTime checkDate = startOfToday;

  while (true) {
    final key = '${checkDate.year}-${checkDate.month}-${checkDate.day}';
    if (streakDates.contains(key)) {
      continuousStreak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    } else {
      break;
    }
  }

  return (continuousStreak, weekStreak);
}
