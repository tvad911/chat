import 'package:flutter/material.dart';
import 'package:client/core/theme/app_colors.dart';

/// E2EE badge shown in headers to indicate encryption status.
class EncryptedBadge extends StatelessWidget {
  final double iconSize;
  final String? label;

  const EncryptedBadge({
    super.key,
    this.iconSize = 14,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: iconSize, color: AppColors.primary),
          if (label != null) ...[
            const SizedBox(width: 4),
            Text(
              label!,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: iconSize * 0.85,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
