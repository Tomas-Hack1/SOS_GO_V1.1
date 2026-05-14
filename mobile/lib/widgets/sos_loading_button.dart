import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class SosLoadingButton extends StatelessWidget {
  final String   label;
  final bool     loading;
  final VoidCallback? onPressed;
  final Color    color;

  const SosLoadingButton({
    super.key,
    required this.label,
    this.loading   = false,
    this.onPressed,
    this.color     = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: loading ? null : LinearGradient(
          colors: [color, Color.lerp(color, Colors.black, 0.15)!],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        color: loading ? AppColors.divider : null,
        boxShadow: loading ? [] : [
          BoxShadow(color: color.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor    : Colors.transparent,
          shape          : RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: loading
          ? const SizedBox(
              width: 24, height: 24,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
            )
          : Text(label,
              style: TextStyle(fontFamily: 'Poppins', 
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
      ),
    );
  }
}
