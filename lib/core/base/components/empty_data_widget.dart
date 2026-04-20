import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/size/text_size.dart';

class EmptyDataWidget extends StatelessWidget {
  final String title;
  final String message;
  final String assetPath;
  const EmptyDataWidget({
    super.key,
    this.title = "",
    this.message = "",
    required this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(assetPath),
          AppSpacing.vertical(AppDimensions.xSmallSpacing),
          CustomText(text: title.tr(), bold: true, size: TextSize.h4),
          AppSpacing.vertical(AppDimensions.xxSmallSpacing),
          CustomText(text: message.tr()),
        ],
      ),
    );
  }
}
