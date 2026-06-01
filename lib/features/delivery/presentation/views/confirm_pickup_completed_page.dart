import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';

class ConfirmPickupCompletedPage extends StatefulWidget {
  const ConfirmPickupCompletedPage({super.key});

  @override
  State<ConfirmPickupCompletedPage> createState() =>
      _ConfirmPickupCompletedPageState();
}

class _ConfirmPickupCompletedPageState
    extends State<ConfirmPickupCompletedPage> {
  final deliveryBloc = getIt<DeliveryBloc>();

  @override
  Widget build(BuildContext context) {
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
            AppSpacing.vertical(AppDimensions.largeSpacing),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: CustomButton.secondaryButton(
                    onPressed: _onDropPkg,
                    label: "drop_pkg".tr(),
                  ),
                ),
                AppSpacing.horizontal(AppDimensions.smallSpacing),
                Expanded(
                  flex: 3,
                  child: CustomButton.primaryButton(
                    onPressed: () {
                      deliveryBloc.startDelivery(deliveryBloc.packageId!);
                      Navigator.popUntil(
                        context,
                        (route) => route.settings.name == PathRoutes.masterPage,
                      );
                    },
                    label: "start_delivery".tr(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onDropPkg() {
    CustomDialog.showQuestionDialog(
      context,
      message: "confirm_drop_pkg".tr(),
      onPositiveTapped: deliveryBloc.dropPkg,
    );
  }
}
