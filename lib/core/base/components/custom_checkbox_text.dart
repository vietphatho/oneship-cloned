import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_checkbox.dart';

class CustomCheckboxText extends StatelessWidget {
  final Function()? onPressed;
  final String text;
  final bool isChecked;
  const CustomCheckboxText({
    super.key,
    this.isChecked = false,
    this.onPressed,
    this.text = "",
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.only(bottom: AppDimensions.mediumSpacing),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomCheckbox(isChecked: isChecked),
            AppSpacing.horizontal(AppDimensions.xSmallSpacing),
            Expanded(child: CustomText(text: text)),
          ],
        ),
      ),
    );
  }
}
