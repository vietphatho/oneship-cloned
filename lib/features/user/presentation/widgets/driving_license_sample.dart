import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_button.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';

class DrivingLicenseSample extends StatelessWidget {
  final Function()? onBack;
  final Function()? onNext;
  const DrivingLicenseSample({super.key, this.onBack, this.onNext});

  @override
  Widget build(BuildContext context) {
    final List<String> idRequirement = [
      "document_validity_requirement".tr(),
      "citizen_age_requirement".tr(),
      "front_driving_license_description".tr(),
      "front_passport_description".tr(),
      "document_full_info_requirement".tr(),
      "document_photo_requirement".tr(),
    ];
    return ScreenMain(
      padding: AppDimensions.mediumPaddingAll,
      onPress: onBack,
      appBarTitle: "Giấy phép lái xe",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: AppDimensions.mediumBorderRadius,
                  child: Image.asset(ImagePath.drivingLicenseFront),
                ),
              ),
              const SizedBox(width: AppDimensions.mediumSpacing),
              Expanded(
                child: ClipRRect(
                  borderRadius: AppDimensions.mediumBorderRadius,
                  child: Image.asset(ImagePath.drivingLicenseBack),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CustomText(text: "sample_image".tr(), size: TextSize.text),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.green400,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(width: 5),
              CustomText(text: "requirements_title".tr(), bold: true),
            ],
          ),
          const SizedBox(height: 10),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            itemBuilder:
                (context, index) => ItemTextNote(text: idRequirement[index]),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.green400,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(width: 5),
              CustomText(text: "ensure_document_not".tr(), bold: true),
            ],
          ),
          const SizedBox(height: 10),
          ItemTextNote(text: idRequirement[4]),
          ItemTextNote(text: idRequirement[5]),
          const SizedBox(height: 10),
          CustomButton(onPressed: onNext!, label: "upload_document".tr()),
        ],
      ),
    );
  }
}

class ItemTextNote extends StatelessWidget {
  final String text;
  const ItemTextNote({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.xSmallSpacing),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.green400,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(child: CustomText(text: text, size: TextSize.text)),
        ],
      ),
    );
  }
}
