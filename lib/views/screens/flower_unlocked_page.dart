import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:gratitude_garden/models/flower_model.dart';
import 'package:gratitude_garden/utils/app_images.dart';
import 'package:gratitude_garden/views/widgets/animated_flower.dart';

class UnlockFlowerPage extends StatefulWidget {
  final FlowerModel flower;

  const UnlockFlowerPage({super.key, required this.flower});

  @override
  State<UnlockFlowerPage> createState() => _UnlockFlowerPageState();
}

class _UnlockFlowerPageState extends State<UnlockFlowerPage> {
  // Flag to enable/disable confetti celebration
  // Set to false to disable confetti without removing code
  static const bool _enableConfetti = true;

  // Confetti controller - only created if confetti is enabled
  ConfettiController? _confettiController;

  @override
  void initState() {
    super.initState();
    if (_enableConfetti) {
      _confettiController = ConfettiController(duration: const Duration(seconds: 3));
      // Start confetti burst when page loads
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _confettiController?.play();
      });
    }
  }

  @override
  void dispose() {
    _confettiController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(AppImages.flowerPetalsFalling),
          // Confetti burst - controlled by _enableConfetti flag
          if (_enableConfetti && _confettiController != null) ...[
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController!,
                blastDirection: pi / 2, // Downward
                maxBlastForce: 5,
                minBlastForce: 2,
                emissionFrequency: 0.05,
                numberOfParticles: 50,
                gravity: 0.1,
                shouldLoop: false,
                colors: const [
                  Colors.pink,
                  Colors.purple,
                  Colors.blue,
                  Colors.green,
                  Colors.yellow,
                  Colors.orange,
                  Colors.red,
                ],
              ),
            ),
            // Confetti from sides
            Align(
              alignment: Alignment.centerLeft,
              child: ConfettiWidget(
                confettiController: _confettiController!,
                blastDirection: 0, // Rightward
                maxBlastForce: 5,
                minBlastForce: 2,
                emissionFrequency: 0.05,
                numberOfParticles: 30,
                gravity: 0.1,
                shouldLoop: false,
                colors: const [
                  Colors.pink,
                  Colors.purple,
                  Colors.blue,
                  Colors.green,
                  Colors.yellow,
                  Colors.orange,
                  Colors.red,
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: ConfettiWidget(
                confettiController: _confettiController!,
                blastDirection: pi, // Leftward
                maxBlastForce: 5,
                minBlastForce: 2,
                emissionFrequency: 0.05,
                numberOfParticles: 30,
                gravity: 0.1,
                shouldLoop: false,
                colors: const [
                  Colors.pink,
                  Colors.purple,
                  Colors.blue,
                  Colors.green,
                  Colors.yellow,
                  Colors.orange,
                  Colors.red,
                ],
              ),
            ),
          ],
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
                tag: widget.flower.imageUrl ?? '',
                child: AnimatedFlower(
                  flower: widget.flower,
                  height: 180,
                  width: 180,
                  animateOnMount: true,
                  showFloating: true,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.flower.name ?? "",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  widget.flower.description ?? "",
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
