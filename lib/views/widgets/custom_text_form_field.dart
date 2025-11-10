import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gratitude_garden/utils/app_theme.dart';

// ignore: must_be_immutable
class CustomTextFormField extends StatefulWidget {
  CustomTextFormField({
    super.key,
    required this.controller,
    required this.validator,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.isPassword = false,
    this.fillColor,
    this.borderColor,
    this.minLines,
    this.textCapitalization,
    this.prefixIconColor,
  });

  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final bool isPassword;
  bool obscureText = true;
  final Color? fillColor;
  final Color? borderColor;
  final Color? prefixIconColor;
  final int? minLines;
  final TextCapitalization? textCapitalization;

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  @override
  Widget build(BuildContext context) {
    if (!widget.isPassword) {
      widget.obscureText = false;
    }

    final fillColor = widget.fillColor ?? AppTheme.surfaceWhite;
    final borderColor = widget.borderColor ?? AppTheme.primaryGreen;

    var inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24.r),
      borderSide: BorderSide(color: borderColor.withOpacity(0.5), width: 3),
    );

    return TextFormField(
      textCapitalization:
          widget.textCapitalization ?? TextCapitalization.sentences,
      maxLines: widget.isPassword ? 1 : (widget.minLines ?? 1),
      minLines: widget.isPassword ? 1 : (widget.minLines ?? 1),
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        fontSize: 20.sp,
        color: AppTheme.textDark,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: widget.obscureText
                    ? Icon(
                        Icons.visibility_off,
                        color: AppTheme.textMedium,
                        size: 28.r,
                      )
                    : Icon(
                        Icons.visibility,
                        color: AppTheme.primaryGreen,
                        size: 28.r,
                      ),
                onPressed: () => setState(() {
                  widget.obscureText = !widget.obscureText;
                }),
              )
            : null,
        labelText: widget.labelText,
        labelStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: AppTheme.textMedium,
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
        ),
        hintText: widget.hintText ?? 'Type here... ✨',
        hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: AppTheme.textMedium.withOpacity(0.6),
          fontSize: 18.sp,
        ),
        border: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24.r),
          borderSide: BorderSide(color: borderColor, width: 4),
        ),
        enabledBorder: inputBorder,
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24.r),
          borderSide: BorderSide(color: AppTheme.accentPink, width: 3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24.r),
          borderSide: BorderSide(color: AppTheme.accentPink, width: 4),
        ),
        prefixIcon: widget.prefixIcon != null
            ? Icon(
                widget.prefixIcon,
                color: widget.prefixIconColor ?? AppTheme.primaryGreen,
                size: 28.r,
              )
            : null,
        filled: true,
        fillColor: fillColor,
        contentPadding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      ),
      validator: widget.validator,
      controller: widget.controller,
    );
  }
}
