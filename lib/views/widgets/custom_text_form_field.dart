import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class CustomTextFormField extends StatefulWidget {
  CustomTextFormField({
    super.key,
    required this.controller,
    required this.validator,
    this.labelText = 'Label',
    this.prefixIcon,
    this.keyboardType,
    this.isPassword = false,
  });

  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String labelText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final bool isPassword;
  bool obscureText = false;

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  @override
  Widget build(BuildContext context) {
    if (widget.isPassword && widget.obscureText == false) {
      widget.obscureText = true;
    }
    return TextFormField(
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      decoration: InputDecoration(
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: widget.obscureText
                    ? Icon(Icons.visibility_off, color: Color(0xFF565D6D))
                    : Icon(Icons.visibility, color: Theme.of(context).colorScheme.primary),
                onPressed: () => setState(() {
                  widget.obscureText = !widget.obscureText;
                }),
              )
            : null,
        labelText: widget.labelText,
        labelStyle: Theme.of(context).textTheme.titleSmall,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
        ),
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, color: Color(0xFF565D6D))
            : null,
      ),
      validator: widget.validator,
      controller: widget.controller,
    );
  }
}
