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
    this.isLocked = false,
  });

  final FlowerModel flower;
  final double? height;
  final double? width;
  final bool animateOnMount;
  final bool showFloating;
  final void Function()? onTap;
  final bool isLocked;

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
  late Animation<double> _shadowOpacityAnimation;

  @override
  void initState() {
    super.initState();

    // Bloom animation (slow scale + fade in for gradual blooming effect)
    _bloomController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _bloomController, curve: Curves.easeOut));

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bloomController, curve: Curves.easeInOut),
    );

    // Shadow opacity animation - starts at 0 and gradually increases with bloom
    _shadowOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _bloomController, curve: Curves.easeOut));

    // Floating animation (gentle up and down) - only starts if showFloating is true
    _floatController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _floatAnimation = Tween<double>(begin: -5.0, end: 5.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    if (widget.animateOnMount) {
      // Start bloom animation
      _bloomController.forward().then((_) {
        // After bloom completes, start floating only if showFloating is true
        if (widget.showFloating) {
          _floatController.repeat(reverse: true);
        }
      });
    } else {
      // No bloom animation, set to final state immediately
      _bloomController.value = 1.0;
      // Start floating immediately if showFloating is true
      if (widget.showFloating) {
        _floatController.repeat(reverse: true);
      }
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
            offset: Offset(0, widget.showFloating ? _floatAnimation.value : 0),
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(
                opacity: _opacityAnimation.value,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // boxShadow: widget.isLocked
                    //     ? null // No shadow for locked flowers
                    //     : [
                    //         BoxShadow(
                    //           color: Colors.black.withOpacity(
                    //             0.2 * _shadowOpacityAnimation.value,
                    //           ),
                    //           blurRadius: 8,
                    //           spreadRadius: 2,
                    //         ),
                    //       ],
                  ),
                  child: widget.isLocked
                      ? ColorFiltered(
                          colorFilter: const ColorFilter.matrix([
                            0.2126, 0.7152, 0.0722, 0, 0, // Red channel
                            0.2126, 0.7152, 0.0722, 0, 0, // Green channel
                            0.2126, 0.7152, 0.0722, 0, 0, // Blue channel
                            0, 0, 0, 1, 0, // Alpha channel
                          ]),
                          child: Opacity(
                            opacity: 0.6,
                            child: Image.asset(
                              widget.flower.lockedImageUrl ??
                                  widget.flower.imageUrl ??
                                  '',
                              height: widget.height,
                              width: widget.width,
                              fit: BoxFit.contain,
                            ),
                          ),
                        )
                      : Image.asset(
                          widget.flower.imageUrl ?? '',
                          height: widget.height,
                          width: widget.width,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
