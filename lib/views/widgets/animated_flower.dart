import 'package:flutter/material.dart';
import 'package:gratitude_garden/models/flower_model.dart';

class AnimatedFlower extends StatefulWidget {
  const AnimatedFlower({
    super.key,
    required this.flower,
    this.height,
    this.width,
    this.animateOnMount = true,
    this.showFloating = true,
    this.onTap,
  });

  final FlowerModel flower;
  final double? height;
  final double? width;
  final bool animateOnMount;
  final bool showFloating;
  final void Function()? onTap;

  @override
  State<AnimatedFlower> createState() => _AnimatedFlowerState();
}

class _AnimatedFlowerState extends State<AnimatedFlower>
    with TickerProviderStateMixin {
  late AnimationController _bloomController;
  late AnimationController _floatController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();

    // Bloom animation (scale + fade in)
    _bloomController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _bloomController,
        curve: Curves.easeOutBack,
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _bloomController,
        curve: Curves.easeOut,
      ),
    );

    // Floating animation (gentle up and down)
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    if (widget.animateOnMount) {
      _bloomController.forward();
    } else {
      _bloomController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _bloomController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_bloomController, _floatController]),
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(
              0,
              widget.showFloating ? _floatAnimation.value : 0,
            ),
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(
                opacity: _opacityAnimation.value,
                child: Image.asset(
                  widget.flower.imageUrl ?? '',
                  height: widget.height,
                  width: widget.width,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

