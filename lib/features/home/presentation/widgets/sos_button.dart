import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';

class SOSButton extends StatelessWidget {
  const SOSButton({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAnimatedPressableWidget(
      onTap: () async {
        Navigator.pushNamed(context, PathRoutes.sosPage);
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.expenseRed, width: 0.2),
          shape: BoxShape.circle,
        ),
        padding: AppDimensions.xxxSmallPaddingAll,
        child: Container(
          width: AppDimensions.defaultHeightOfSwitch,
          height: AppDimensions.defaultHeightOfSwitch,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.expenseRed),
            borderRadius: BorderRadius.circular(100),
            color: Colors.white,
          ),
          padding: AppDimensions.xxSmallPaddingAll,
          child: const FittedBox(
            child: CustomText(
              text: "SOS",
              color: AppColors.expenseRed,
              bold: true,
            ),
          ),
        ),
      ),
    );
  }
}
