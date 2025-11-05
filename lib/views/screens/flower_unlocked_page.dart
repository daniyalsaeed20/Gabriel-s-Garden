import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/widgets/animated_flower.dart';

class UnlockFlowerPage extends StatelessWidget {
  final FlowerModel flower;

  const UnlockFlowerPage({super.key, required this.flower});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(AppImages.flowerPetalsFalling),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "🌸 New Flower Unlocked!",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Hero(
                tag: flower.imageUrl ?? '',
                child: AnimatedFlower(
                  flower: flower,
                  height: 180,
                  width: 180,
                  animateOnMount: true,
                  showFloating: true,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                flower.name ?? "",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  flower.description ?? "",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.back(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Text(
                    "Continue",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
