import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class AnimatedDropIndicator extends StatelessWidget {
  final bool isVisible;
  final bool isImmediate; // Флаг для мгновенного появления

  const AnimatedDropIndicator({
    super.key,
    required this.isVisible,
    this.isImmediate = false,
  });

  @override
  Widget build(BuildContext context) {
    final double targetHeight = isVisible ? 70 : 0;

    return AnimatedContainer(
      // Если нужно мгновенно, ставим длительность 0
      duration: (isImmediate || !isVisible) ? Duration.zero : const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      height: targetHeight,
      width: double.infinity,
      child: isVisible
          ? Container(
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.dropIndicator,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.dropIndicatorBorder),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
