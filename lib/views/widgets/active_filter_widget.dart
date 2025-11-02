import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class ActiveFilterWidget extends StatelessWidget {
  final int activeFilterCount;
  final VoidCallback? onTap;

  const ActiveFilterWidget({
    super.key,
    required this.activeFilterCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderPrimary),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (activeFilterCount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.lightError,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  activeFilterCount.toString(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.backgroundPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              'Filter',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.fontPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
