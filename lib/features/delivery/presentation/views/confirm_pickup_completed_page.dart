import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';

class ConfirmPickupCompletedPage extends StatelessWidget {
  const ConfirmPickupCompletedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final deliveryBloc = getIt<DeliveryBloc>();
    return ScreenMain(
      isBack: false,
      appBarTitle: "confirm_pickup".tr(),
      child: Container(
        padding: AppDimensions.mediumPaddingAll,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.green100,
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Icon(
                Icons.check,
                color: AppColors.green600,
                size: 20,
              ),
            ),
            const SizedBox(height: 10),
            CustomText(text: "received_goods_successfully".tr(), bold: true),
            const SizedBox(height: 10),
            CustomText(
              textAlign: TextAlign.center,
              text: "received_goods_description".tr(),
            ),
            const SizedBox(height: 10),
            CustomButton.primaryButton(
              onPressed: () {
                deliveryBloc.startDelivery(deliveryBloc.packageId!);
                Navigator.popUntil(
                  context,
                  (route) => route.settings.name == PathRoutes.masterPage,
                );
              },
              label: "start_delivery".tr(),
            ),
          ],
        ),
      ),
    );
  }
}
