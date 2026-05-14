import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String                label;
  final String?               hint;
  final IconData              icon;
  final TextInputType         keyboardType;
  final bool                  obscure;
  final Widget?               suffixIcon;
  final String? Function(String?)? validator;
  final int                   maxLines;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.obscure      = false,
    this.suffixIcon,
    this.validator,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller       : controller,
      keyboardType     : keyboardType,
      obscureText      : obscure,
      maxLines         : obscure ? 1 : maxLines,
      style            : TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary, fontSize: 15),
      validator        : validator,
      decoration: InputDecoration(
        labelText       : label,
        hintText        : hint,
        prefixIcon      : Icon(icon, color: AppColors.primary, size: 22),
        suffixIcon      : suffixIcon,
        filled          : true,
        fillColor       : AppColors.surface,
        labelStyle      : TextStyle(fontFamily: 'Poppins', color: AppColors.textSecondary, fontSize: 14),
        hintStyle       : TextStyle(fontFamily: 'Poppins', color: AppColors.textHint, fontSize: 14),
        border          : OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider)),
        enabledBorder   : OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider)),
        focusedBorder   : OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2)),
        errorBorder     : OutlineInputBorder(borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error)),
        contentPadding  : const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
