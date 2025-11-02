import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme/app_colors.dart';

class FilterDropdownCategoryWidget extends StatelessWidget {
  final String label;
  final List<String> items;
  final String? selectedValue;
  final Function(String?)? onChanged;

  const FilterDropdownCategoryWidget({
    super.key,
    required this.label,
    required this.items,
    this.selectedValue,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(100),
      onTap: () {
        if (onChanged != null && items.isNotEmpty) {
          showModalBottomSheet(
            context: context,
            builder: (context) {
              return ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return InkWell(
                    onTap: () {
                      onChanged?.call(item);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: selectedValue == item
                                      ? AppColors.primaryBase
                                      : AppColors.fontPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                          Radio(
                            visualDensity: VisualDensity.compact,
                            value: item,
                            groupValue: selectedValue,
                            onChanged: (value) {
                              onChanged?.call(value);
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.borderPrimary),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedValue ?? label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.fontPrimary),
            ),
            const SizedBox(width: 8),
            Icon(
              PhosphorIconsRegular.caretDown,
              size: 16,
              color: AppColors.fontSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
