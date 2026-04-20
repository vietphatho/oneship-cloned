import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/services/sound_effect.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';

class ConfirmDeliveryCompletedPage extends StatelessWidget {
  const ConfirmDeliveryCompletedPage({super.key});

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return ScreenMain(
      isBack: false,
      appBarTitle: "delivery_successfully".tr(),
      child: Container(
        padding: AppDimensions.mediumPaddingAll,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              ImagePath.imageDelivery,
              width: MediaQuery.of(context).size.width * 0.3,
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomText(
              text: "delivery_successfully".tr(),
              bold: true,
              textStyle: AppTextStyles.titleLarge,
              color: colorScheme.onSurface,
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomText(
              textAlign: TextAlign.center,
              text: "confirm_delivery_description".tr(),
              textStyle: AppTextStyles.bodyLarge,
              color: colorScheme.onSurface,
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomButton.primaryButton(
              onPressed: () {
                getIt<DeliveryBloc>().continueDelivery();
                final SoundEffect soundEffect = getIt.get();

                soundEffect.playDeliveryCompleted();
                Navigator.popUntil(
                  context,
                  (route) => route.settings.name == PathRoutes.masterPage,
                );
              },
              label: "continue".tr(),
            ),
          ],
        ),
      ),
    );
  }
}
