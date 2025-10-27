import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    var inputBorder = OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: BorderSide(color: widget.borderColor ?? Theme.of(context).colorScheme.outline),
        );
    return TextFormField( 
      textCapitalization: widget.textCapitalization??TextCapitalization.none,
      maxLines:  widget.isPassword?1:null,
      minLines: widget.isPassword?null:widget.minLines??1,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      decoration: InputDecoration(
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: widget.obscureText
                    ? Icon(Icons.visibility_off, color: Color(0xFF565D6D))
                    : Icon(
                        Icons.visibility,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                onPressed: () => setState(() {
                  widget.obscureText = !widget.obscureText;
                }),
              )
            : null,
        labelText: widget.labelText,
        labelStyle: Theme.of(context).textTheme.titleSmall,
        hintText: widget.hintText,
        hintStyle:Theme.of(context).textTheme.labelLarge ,
        border: inputBorder,
        focusedBorder: inputBorder,
        enabledBorder: inputBorder,
        
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, color: Color(0xFF565D6D))
            : null,
        filled: widget.fillColor != null,
        fillColor: widget.fillColor,
      ),
      validator: widget.validator,
      controller: widget.controller,
    );
  }
}
