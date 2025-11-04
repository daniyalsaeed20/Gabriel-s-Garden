import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.buttonText,
    this.onTap,
    this.buttonColor,
    this.borderedButtonColor,
    this.isLoading = false,
    this.isExpanded = true,
    this.isDense = false,
  });

  final String buttonText;
  final void Function()? onTap;
  final Color? buttonColor;
  final Color? borderedButtonColor;
  final bool isLoading;
  final bool isExpanded;
  final bool isDense;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: isExpanded ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          vertical: isDense ? 10.r : 16.r,
          horizontal: 24.r,
        ),
        decoration: BoxDecoration(
          color: borderedButtonColor != null
              ? Theme.of(context).colorScheme.onPrimary
              : buttonColor ?? Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(10.r),
          border: borderedButtonColor != null
              ? Border.all(color: borderedButtonColor!)
              : null,
        ),
        child: isExpanded
            ? Center(
                child: isLoading
                    ? CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.onPrimary,
                      )
                    : Text(
                        buttonText,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: borderedButtonColor ?? Colors.white,
                            ),
                      ),
              )
            : isLoading
            ? CircularProgressIndicator(
                color: Theme.of(context).colorScheme.onPrimary,
              )
            : Text(
                buttonText,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: borderedButtonColor ?? Colors.white,
                ),
              ),
      ),
    );
  }
}
