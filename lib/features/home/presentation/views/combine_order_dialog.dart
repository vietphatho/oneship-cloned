import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/combine_order_info.dart';

class MergePkgsConfirmDialog {
  static Future<void> show(BuildContext context) {
    final DeliveryBloc _deliveryBloc = getIt.get();

    return CustomDialog.showDefaultDialog(
      context,
      child: _MergePkgsConfirmDialogView(
        package: _deliveryBloc.currentPackage!,
        onNavigate: () {
          if (_deliveryBloc.closestOrder != null) {
            _showDialogSuggestCombinePackage(context);
          } else {
            _deliveryBloc.pickupPackage(_deliveryBloc.currentPackage!.id!);
          }
        },
      ),
    );
  }

  static void _showDialogSuggestCombinePackage(BuildContext context) {
    final DeliveryBloc _deliveryBloc = getIt.get();

    CustomDialog.showQuestionDialog(
      context,
      title: "notification",
      positiveButtonText: "continue",
      message: "you_should_complete_order_before_navigate_to_shop".tr(
        args: ["${_deliveryBloc.closestOrder?.trackingCode}"],
      ),
      onPositiveTapped: () {
        _deliveryBloc.pickupPackage(_deliveryBloc.currentPackage!.id!);
      },
    );
  }
}

class _MergePkgsConfirmDialogView extends StatelessWidget {
  final Function()? onNavigate;
  final AssignedPackage package;
  final Function()? onHidden;
  const _MergePkgsConfirmDialogView({
    super.key,
    required this.package,
    this.onNavigate,
    this.onHidden,
  });

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Material(
      color: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                width: AppDimensions.getScreenWidth() / 1.125,
                alignment: Alignment.topLeft,
                padding: AppDimensions.mediumPaddingHorizontal,
                decoration: const BoxDecoration(
                  color: AppColors.green800,
                  borderRadius: AppDimensions.largeBorderRadius,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      alignment: Alignment.centerLeft,
                      height: 50,
                      child: Text(
                        "combine_order".tr(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    CombineOrderInfo(
                      package: package,
                      onArrived: () {},
                      onNavigate: () {},
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 50,
                child: Container(
                  padding: AppDimensions.mediumPaddingAll,
                  width: AppDimensions.getScreenWidth() / 1.125,
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: AppDimensions.largeBorderRadius,
                  ),
                  child: CombineOrderInfo(
                    package: package,
                    onArrived: onHidden?.call,
                    onNavigate: onNavigate?.call,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
