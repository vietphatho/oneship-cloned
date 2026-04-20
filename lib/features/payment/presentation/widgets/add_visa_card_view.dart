import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_date_time_picker.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';

class AddVisaCardView extends StatelessWidget {
  const AddVisaCardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: CustomDateTimePicker(label: "expired_date".tr())),
        AppSpacing.horizontal(AppDimensions.mediumSpacing),
        Expanded(child: CustomTextField(lableText: "bank_card_number".tr())),
      ],
    );
  }
}
