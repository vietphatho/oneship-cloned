import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/routes/app_navigator.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';

class ReturnOrdersConfirmationDialog {
  static void show(
    BuildContext context, {
    void Function()? onCancelReturningOrders,
  }) {
    CustomDialog.showCustomDialog(
      context,
      child: _ReturnOrdersConfirmationDialogView(
        onCancelReturningOrders: onCancelReturningOrders,
      ),
      padding: EdgeInsets.zero,
    );
  }
}

class _ReturnOrdersConfirmationDialogView extends StatelessWidget {
  const _ReturnOrdersConfirmationDialogView({this.onCancelReturningOrders});

  final void Function()? onCancelReturningOrders;

  @override
  Widget build(BuildContext context) {
    final OrderManagementBloc orderManagementBloc = getIt.get();
    var colorScheme = AppTheme.getColorScheme(context);
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: CustomAnimatedPressableWidget(
            onTap: () {
              Navigator.pop(context, false);
            },
            child: const Padding(
              padding: AppDimensions.smallPaddingAll,
              child: Icon(Icons.close_rounded),
            ),
          ),
        ),
        Image.asset(
          ImagePath.iconWarehouse,
          width: AppDimensions.smallIconSize * 3,
        ),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        CustomText(
          text: "confirm_return_orders".tr(),
          textStyle: AppTextStyles.titleLarge,
          color: colorScheme.onSurfaceVariant,
          shadows:
              isDarkMode
                  ? null
                  : const [
                    Shadow(color: AppColors.neutral9, blurRadius: 24),
                    Shadow(color: Colors.white, blurRadius: 40),
                  ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.mediumSpacing,
            vertical: AppDimensions.mediumSpacing,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset(
                    ImagePath.iconPackage,
                    color: colorScheme.secondary,
                  ),
                  AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                  Expanded(
                    child: CustomText(
                      text:
                          "${"total_order".tr()}: ${orderManagementBloc.returnedOrders.length}",
                      textStyle: AppTextStyles.bodyLarge,
                      color: colorScheme.onSurface,
                      shadows:
                          isDarkMode
                              ? null
                              : const [
                                Shadow(
                                  color: AppColors.neutral9,
                                  blurRadius: 24,
                                ),
                                Shadow(color: Colors.white, blurRadius: 40),
                              ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vertical(AppDimensions.xxSmallSpacing),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset(
                    ImagePath.iconLocatinOrder,
                    color: colorScheme.secondary,
                  ),
                  AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                  Expanded(
                    child: CustomText(
                      text: "${orderManagementBloc.selectedHub?.address}",
                      textStyle: AppTextStyles.bodyLarge,
                      color: colorScheme.onSurface,
                      shadows:
                          isDarkMode
                              ? null
                              : const [
                                Shadow(
                                  color: AppColors.neutral9,
                                  blurRadius: 24,
                                ),
                                Shadow(color: Colors.white, blurRadius: 40),
                              ],
                    ),
                  ),
                ],
              ),
              AppSpacing.vertical(AppDimensions.xxSmallSpacing),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset(
                    ImagePath.iconCall,
                    color: colorScheme.secondary,
                  ),
                  AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                  Expanded(
                    child: CustomText(
                      text: "${orderManagementBloc.selectedHub?.phone}",
                      textStyle: AppTextStyles.bodyLarge,
                      color: colorScheme.onSurface,
                      shadows:
                          isDarkMode
                              ? null
                              : const [
                                Shadow(
                                  color: AppColors.neutral9,
                                  blurRadius: 24,
                                ),
                                Shadow(color: Colors.white, blurRadius: 40),
                              ],
                    ),
                  ),
                ],
              ),

              AppSpacing.vertical(AppDimensions.mediumSpacing),
              CustomText(
                text: "return_orders_attention".tr(),
                textStyle: AppTextStyles.bodyLarge,
                fontStyle: FontStyle.italic,
                color: isDarkMode ? AppColors.neutral6 : AppColors.neutral5,
                shadows:
                    isDarkMode
                        ? null
                        : const [
                          Shadow(color: AppColors.neutral9, blurRadius: 24),
                          Shadow(color: Colors.white, blurRadius: 40),
                        ],
              ),
              AppSpacing.vertical(AppDimensions.mediumSpacing),
              Row(
                children: [
                  Expanded(
                    child: CustomButton.secondaryButton(
                      label: "cancel_return_orders".tr(),
                      onPressed: () {
                        Navigator.pop(context, true);
                        onCancelReturningOrders?.call();
                      },
                    ),
                  ),
                  AppSpacing.horizontal(AppDimensions.smallSpacing),
                  Expanded(
                    child: CustomButton.primaryButton(
                      label: "return_orders".tr(),
                      onPressed: () {
                        Navigator.pop(context, true);
                        final currentLocation = LocationManager.currentLocation;
                        if (currentLocation != null &&
                            orderManagementBloc.returnedOrders.isNotEmpty) {
                          orderManagementBloc.returnOrdersToHub(
                            currentLocation,
                          );
                        } else {
                          CustomDialog.showErrorDialog(
                            AppNavigator.globalContext,
                            message: "please_select_orders_to_return".tr(),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
