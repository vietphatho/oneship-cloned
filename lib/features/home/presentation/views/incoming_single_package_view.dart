import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/circular_coundown.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/order_information.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/timer_controller.dart';

class IncomingSinglePackageView extends StatelessWidget {
  final AssignedPackage package;
  final TimerController? countDownController;
  final Function(AssignedPackage package)? onTimeout;

  final Function(AssignedPackage package)? onSelected;
  final Function(AssignedPackage package)? onCanceled;

  const IncomingSinglePackageView({
    super.key,
    this.onSelected,
    this.onCanceled,
    required this.package,
    this.countDownController,
    this.onTimeout,
  });

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return IntrinsicHeight(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            alignment: Alignment.topLeft,
            margin: AppDimensions.mediumPaddingHorizontal,
            decoration: const BoxDecoration(
              color: AppColors.green800,
              borderRadius: AppDimensions.largeBorderRadius,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.smallSpacing,
                    horizontal: AppDimensions.mediumSpacing,
                  ),
                  child: CustomText(
                    text: "shopping_bag".tr(),
                    textStyle: AppTextStyles.titleLarge,
                    color: Colors.white,
                  ),
                ),
                Container(
                  padding: AppDimensions.mediumPaddingAll,
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: AppDimensions.largeBorderRadius,
                  ),
                  child: OrderInformation(
                    package: package,
                    onCanceled: () {
                      Navigator.pop(context);
                      onCanceled?.call(package);
                    },
                    onSelected: () {
                      Navigator.pop(context);
                      onSelected?.call(package);
                    },
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: -25,
            child: CircularCoundown(
              key: ValueKey(package.id),
              timerController: countDownController,
              timeoutSeconds: package.getRemainingTimeOut(),
              onTimeout: () {
                onTimeout?.call(package);
              },
            ),
          ),
        ],
      ),
    );
  }
}
