import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/size/text_size.dart';

class InfoCard extends StatelessWidget {
  final Function()? onPress;
  final String title;
  final double height;
  final String pathImage;
  const InfoCard({
    super.key,
    required this.onPress,
    required this.title,
    this.height = 100,
    this.pathImage = "",
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: pathImage.isEmpty ? onPress : null,
      child: Container(
        width: AppDimensions.getSize(context).width,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.grey200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppDimensions.xSmallSpacing),
              child: CustomText(text: title, bold: true),
            ),
            DottedBorder(
              options: const RoundedRectDottedBorderOptions(
                borderPadding: EdgeInsets.all(4),
                strokeWidth: 1,
                dashPattern: [10, 5],
                radius: Radius.circular(8),
                color: AppColors.brown600,
                padding: EdgeInsets.all(4),
              ),
              child: Container(
                height: pathImage.isNotEmpty ? height : 100,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.grey200),
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.grey100,
                ),
                alignment: Alignment.center,
                width: AppDimensions.getSize(context).width,
                child:
                    pathImage.isNotEmpty
                        ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(pathImage),
                            width: double.infinity,
                          ),
                        )
                        : CustomText(
                          text: "upload_image_title".tr(),
                          size: TextSize.text,
                          color: AppColors.brown600,
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
