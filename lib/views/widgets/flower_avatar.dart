
import 'package:flutter/material.dart';
import 'package:gratitude_garden/models/flower_model.dart';

class FlowerAvatar extends StatelessWidget {
  const FlowerAvatar({
    super.key,
    required this.flower,
     this.onTap,
     this.isSelected = false,
  });

  final FlowerModel flower;
  final void Function()? onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
    onTap: onTap,
    child: CircleAvatar(
      radius: isSelected?44:43,
      backgroundColor: isSelected? Theme.of(context).colorScheme.tertiary: Theme.of(context).colorScheme.secondary,
      child: CircleAvatar(
      radius: 40,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,  
      backgroundImage: AssetImage(flower.imageUrl!,),
    ),
    ),
                              );
  }
}
