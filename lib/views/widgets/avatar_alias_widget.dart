import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class AvatarAliasWidget extends StatelessWidget {
  final Color? backgroundColor;
  final Color? textColor;
  final String? text;
  final String? imageUrl;
  final double? width;
  final double? height;
  final double? radius;
  final VoidCallback? onTap;

  const AvatarAliasWidget({
    super.key,
    this.backgroundColor,
    this.textColor,
    this.text,
    this.imageUrl,
    this.width = 32,
    this.height = 32,
    this.radius = 8,
    this.onTap,
  });

  String _getInitials() {
    if (text == null || text!.isEmpty) return '';

    final names = text!.trim().split(' ');

    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else if (names.length == 1 && names[0].isNotEmpty) {
      return names[0][0].toUpperCase();
    }

    return '';
  }

  @override
  Widget build(BuildContext context) {
    final double fontSize = (width ?? 32) * (13 / 32);
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    Widget avatarContent;

    if (hasImage) {
      avatarContent = ClipRRect(
        borderRadius: BorderRadius.circular(radius ?? 8),
        child: Image.network(
          imageUrl!,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: backgroundColor ?? Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(radius ?? 8),
              ),
              child: Center(
                child: Text(
                  _getInitials(),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: textColor ?? AppColors.fontSecondary,
                  ),
                ),
              ),
            );
          },
        ),
      );
    } else {
      avatarContent = Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.borderPrimary,
          borderRadius: BorderRadius.circular(radius ?? 8),
        ),
        child: Center(
          child: Text(
            _getInitials(),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor ?? AppColors.fontSecondary,
            ),
          ),
        ),
      );
    }

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius ?? 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius ?? 8),
          child: avatarContent,
        ),
      );
    }

    return avatarContent;
  }
}
