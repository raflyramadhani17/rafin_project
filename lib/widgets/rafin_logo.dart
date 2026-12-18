import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Logo RAFIN: kotak emerald dengan huruf R dan panah naik.
class RafinLogo extends StatelessWidget {
  final double size;
  const RafinLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.emerald, AppColors.emeraldDark],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.emerald.withAlpha(90),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'R',
            style: TextStyle(
              color: AppColors.white,
              fontSize: size * 0.55,
              fontWeight: FontWeight.w800,
            ),
          ),
          Positioned(
            right: size * 0.14,
            bottom: size * 0.14,
            child: Icon(
              Icons.trending_up_rounded,
              color: AppColors.white.withAlpha(220),
              size: size * 0.22,
            ),
          ),
        ],
      ),
    );
  }
}
