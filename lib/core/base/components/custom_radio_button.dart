import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';

class CustomRadioButton extends StatelessWidget {
  const CustomRadioButton({
    super.key,
    required this.value,
    this.label,
    this.onChanged,
    this.activeColor,
  });

  final bool value;
  final String? label;
  final void Function(bool value)? onChanged;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onChanged?.call(!value);
      },
      child: Row(
        children: [
          value
              ? const Icon(
                CupertinoIcons.check_mark_circled_solid,
                color: AppColors.appColor,
              )
              : const Icon(CupertinoIcons.circle, color: AppColors.neutral6),
          if (label != null) ...[
            AppSpacing.horizontal(AppDimensions.xSmallSpacing),
            CustomText(text: label),
          ],
        ],
      ),
    );
  }
}
