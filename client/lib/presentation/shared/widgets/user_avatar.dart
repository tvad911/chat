import 'package:flutter/material.dart';
import 'package:client/core/theme/app_colors.dart';

/// Reusable user avatar with online indicator.
class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String displayName;
  final double size;
  final bool isOnline;

  const UserAvatar({
    super.key,
    this.imageUrl,
    required this.displayName,
    this.size = 48,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withAlpha(200),
                AppColors.primaryLight.withAlpha(160),
              ],
            ),
          ),
          child: imageUrl != null && imageUrl!.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _initials(),
                  ),
                )
              : _initials(),
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: AppColors.online,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.bgDark,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _initials() {
    final parts = displayName.split(' ');
    final initials = parts.length > 1
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : displayName.substring(0, displayName.length.clamp(0, 2)).toUpperCase();

    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.35,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
