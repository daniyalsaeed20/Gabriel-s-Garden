import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({super.key,
    required this.buttonText,
    this.onTap,
    this.buttonColor,
    this.isLoading = false,
    this.isExpanded = true,
    });

  final String buttonText;
  final void Function()? onTap;
  final Color? buttonColor;
  final bool isLoading;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: isExpanded ? double.infinity : null,
            padding:  EdgeInsets.symmetric(vertical: 16.r, horizontal: 24.r),
            decoration: BoxDecoration(
              color: buttonColor ?? Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: isExpanded?Center(
              child: Text(
                buttonText,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ):
            Text(
              buttonText,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
         if (isLoading)
          CircularProgressIndicator(
            color:Theme.of(context).colorScheme.onPrimary,
          ),
        ],
      ),
    );
  }
}