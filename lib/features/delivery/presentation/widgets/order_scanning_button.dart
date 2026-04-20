import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/orders_scanning_page.dart';

class OrderScanningButton extends StatelessWidget {
  const OrderScanningButton({super.key, required this.onValidate});

  final bool Function(String value) onValidate;

  @override
  Widget build(BuildContext context) {
    return CustomAnimatedPressableWidget(
      onTap: () {
        Navigator.pushNamed<String>(
          context,
          PathRoutes.ordersScanningPage,
          arguments: {
            OrdersScanningPage.callbackKey: (String scannedValue) {
              return onValidate(scannedValue);
            },
          },
        );
      },
      child: Container(
        height: AppDimensions.heightButton,
        width: AppDimensions.heightButton,
        decoration: const BoxDecoration(
          borderRadius: AppDimensions.mediumBorderRadius,
          color: Colors.white,
        ),
        child: const Icon(
          CupertinoIcons.qrcode,
          color: AppColors.neutral2,
          size: AppDimensions.largeIconSize,
        ),
      ),
    );
  }
}
