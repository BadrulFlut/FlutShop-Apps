import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme/app_colors.dart';

enum SortOrder { ascending, descending }

class SwitchAscDescWidget extends StatefulWidget {
  final SortOrder initialOrder;
  final Function(SortOrder)? onChanged;

  const SwitchAscDescWidget({
    super.key,
    this.initialOrder = SortOrder.ascending,
    this.onChanged,
  });

  @override
  State<SwitchAscDescWidget> createState() => _SwitchAscDescWidgetState();
}

class _SwitchAscDescWidgetState extends State<SwitchAscDescWidget> {
  late SortOrder _currentOrder;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.initialOrder;
  }

  void _toggleOrder() {
    setState(() {
      _currentOrder = _currentOrder == SortOrder.ascending
          ? SortOrder.descending
          : SortOrder.ascending;
    });
    widget.onChanged?.call(_currentOrder);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _toggleOrder,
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
            Icon(
              _currentOrder == SortOrder.ascending
                  ? PhosphorIconsRegular.caretUp
                  : PhosphorIconsRegular.caretDown,
              size: 16,
              color: AppColors.fontSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              _currentOrder == SortOrder.ascending ? 'Asc' : 'Desc',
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
