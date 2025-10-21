import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/controllers/nav_controller.dart';
import 'package:gratitude_garden/views/widgets/custom_button.dart';

class StreakPage extends StatefulWidget {
  const StreakPage({Key? key}) : super(key: key);

  @override
  State<StreakPage> createState() => _StreakPageState();
}

class _StreakPageState extends State<StreakPage> {
  int streakCount = 2;
  bool animate = false;

  // Example weekly streak (Mon–Sun)
  final List<bool> weekStreak = [true, false, true, true, false, false, false];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      setState(() {
        animate = true;
      });
    });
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
                    color: active ? Theme.of(context).colorScheme.primary : Colors.grey.shade200,
                    shape: BoxShape.circle,
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                              blurRadius: 8,
                              spreadRadius: 2,
                            )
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
      backgroundColor: Colors.white, // white background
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
                     Icon(Icons.eco,
                        color: Theme.of(context).colorScheme.primary, size: 80), // flower
                    const SizedBox(height: 10),
                    Text(
                      "$streakCount Day Streak",
                      style:  TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                        shadows: [
                          Shadow(
                            blurRadius: 10,
                            color: Theme.of(context).colorScheme.primary,
                            offset: Offset(0, 0),
                          )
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
            SizedBox(height: 100,),
            Padding(
              padding: const EdgeInsets.all(16),
              child: CustomButton(buttonText: 'Continue'
              ,
              onTap: (){
                Get.put( NavController()).changeTabIndex(2);
                Get.back();
              },),
            ),
            SizedBox(height: 20,)
          ],
        ),
      ),
    );
  }
}
