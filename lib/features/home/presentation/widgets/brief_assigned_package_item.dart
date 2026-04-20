import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/configuration_management.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/circular_coundown.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/order_information.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/timer_controller.dart';

class BriefAssignedPackageItem extends StatefulWidget {
  const BriefAssignedPackageItem({
    super.key,
    required this.package,
    required this.onTimeOut,
    this.timerController,
    this.isExpanded = false,
    this.onExpandedChanged,
    this.onSelected,
  });

  final AssignedPackage package;
  final bool isExpanded;
  final TimerController? timerController;

  final void Function(AssignedPackage package)? onTimeOut;
  final void Function()? onSelected;
  final void Function(bool expanded, String packageId)? onExpandedChanged;

  @override
  State<BriefAssignedPackageItem> createState() =>
      _BriefAssignedPackageItemState();
}

class _BriefAssignedPackageItemState extends State<BriefAssignedPackageItem>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  late bool isExpanded;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    isExpanded = widget.isExpanded;
  }

  @override
  void didUpdateWidget(covariant BriefAssignedPackageItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isExpanded != widget.isExpanded) {
      isExpanded = widget.isExpanded;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controllerToUse =
        (widget.timerController != null &&
                widget.timerController!.id == widget.package.id)
            ? widget.timerController
            : null;
    var colorScheme = AppTheme.getColorScheme(context);

    return GestureDetector(
      onTap: () {
        setState(() {
          isExpanded = !isExpanded;
          widget.onExpandedChanged?.call(isExpanded, widget.package.id!);
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.xSmallSpacing,
        ),
        child: Column(
          children: [
            Row(
              children: [
                CircularCoundown(
                  key: ValueKey(widget.package.id),
                  timerController: controllerToUse,
                  timeoutSeconds: widget.package.timeoutSeconds,
                  onTimeout: () => widget.onTimeOut?.call(widget.package),
                ),
                AppSpacing.horizontal(AppDimensions.mediumSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // appear/disappear the small label with slide   fade
                      AnimatedSwitcher(
                        duration: Constant.tweenTransitionDur,
                        transitionBuilder: (child, anim) {
                          final offsetAnim = Tween<Offset>(
                            begin: const Offset(0, -0.25),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: anim,
                              curve: Curves.easeOut,
                            ),
                          );
                          return SlideTransition(
                            position: offsetAnim,
                            child: FadeTransition(opacity: anim, child: child),
                          );
                        },
                        child:
                            isExpanded &&
                                    ConfigurationManagement.incomeVisibility
                                ? Padding(
                                  key: const ValueKey('label_expanded'),
                                  padding: const EdgeInsets.only(
                                    top: AppDimensions.xxSmallSpacing,
                                  ),
                                  child: CustomText(
                                    text: "shipper_actually_received".tr(),
                                    textStyle: AppTextStyles.bodyMedium,
                                    color: AppColors.neutral4,
                                  ),
                                )
                                : const SizedBox.shrink(
                                  key: ValueKey('label_collapsed'),
                                ),
                      ),
                      if (ConfigurationManagement.incomeVisibility)
                        CustomText(
                          text: StringUtils.formatCurrency(
                            widget.package.shippingFee,
                            withUnit: true,
                          ),
                          textStyle: AppTextStyles.titleLarge,
                          color: colorScheme.secondary,
                        ),

                      // the general info appears only when collapsed; animate vertical size
                      AnimatedSwitcher(
                        duration: Constant.tweenTransitionDur,
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, anim) {
                          // SizeTransition gives vertical resize effect
                          return SizeTransition(
                            sizeFactor: anim,
                            axis: Axis.vertical,
                            axisAlignment: -1.0,
                            child: FadeTransition(opacity: anim, child: child),
                          );
                        },
                        child:
                            !isExpanded
                                ? _PackageGeneralInfo(
                                  key: ValueKey('general_${widget.package.id}'),
                                  package: widget.package,
                                )
                                : const SizedBox.shrink(
                                  key: ValueKey('general_hidden'),
                                ),
                      ),
                    ],
                  ),
                ),
                _ExpandedIconButton(isExpanded: isExpanded),
              ],
            ),
            ClipRect(
              child: TweenAnimationBuilder<double>(
                duration: Constant.tweenTransitionDur,
                curve: Curves.easeInOut,
                tween: Tween(
                  begin: isExpanded ? 0.0 : 0.0,
                  end: isExpanded ? 1.0 : 0.0,
                ),
                builder: (context, t, child) {
                  return Align(
                    alignment: Alignment.topCenter,
                    heightFactor: t,
                    child: Opacity(opacity: t, child: child),
                  );
                },
                child: _ExpandedInfo(
                  key: ValueKey('expanded_${widget.package.id}'),
                  package: widget.package,
                  onConfirmed: () {
                    Navigator.pop(context);
                    widget.onSelected?.call();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpandedIconButton extends StatelessWidget {
  const _ExpandedIconButton({required this.isExpanded, this.onTap});

  final bool isExpanded;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.smallSpacing,
          AppDimensions.smallSpacing,
          0,
          AppDimensions.smallSpacing,
        ),
        child: Icon(
          isExpanded
              ? Icons.keyboard_arrow_up_rounded
              : Icons.keyboard_arrow_down_rounded,
          color: AppColors.neutral6,
        ),
      ),
    );
  }
}

class _PackageGeneralInfo extends StatelessWidget {
  const _PackageGeneralInfo({super.key, required this.package});

  final AssignedPackage package;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.xxSmallSpacing),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            children: [
              SvgPicture.asset(
                ImagePath.iconPackage,
                width: AppDimensions.xSmallIconSize,
                colorFilter:
                    isDarkMode
                        ? const ColorFilter.mode(
                          AppColors.accentColor2,
                          BlendMode.srcIn,
                        )
                        : null,
              ),
              AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
              CustomText(
                text: "${(package.orderCount)} đơn",
                textStyle: AppTextStyles.bodyMedium,
                color: colorScheme.onSurface,
              ),
            ],
          ),
          const CustomText(text: "|", color: AppColors.grey200),
          Row(
            children: [
              SvgPicture.asset(
                ImagePath.iconLocation,
                width: AppDimensions.xSmallIconSize,
                colorFilter:
                    isDarkMode
                        ? const ColorFilter.mode(
                          AppColors.accentColor2,
                          BlendMode.srcIn,
                        )
                        : null,
              ),
              AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
              CustomText(
                text: FunctionUtils.formatDistance(package.distance),
                textStyle: AppTextStyles.bodyMedium,
                color: colorScheme.onSurface,
              ),
            ],
          ),
          const CustomText(text: "|", color: AppColors.grey200),
          Row(
            children: [
              SvgPicture.asset(
                ImagePath.iconClock,
                width: AppDimensions.xSmallIconSize,
                colorFilter:
                    isDarkMode
                        ? const ColorFilter.mode(
                          AppColors.accentColor2,
                          BlendMode.srcIn,
                        )
                        : null,
              ),
              AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
              CustomText(
                text: "${(package.duration / 60000).round()}p",
                textStyle: AppTextStyles.bodyMedium,
                color: colorScheme.onSurface,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExpandedInfo extends StatelessWidget {
  const _ExpandedInfo({super.key, required this.package, this.onConfirmed});

  final AssignedPackage package;
  final void Function()? onConfirmed;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Column(
      children: [
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        HeaderShipInfo(package: package),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: AppColors.neutral6,
                borderRadius: AppDimensions.smallBorderRadius,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.xSmallSpacing,
                vertical: AppDimensions.xxSmallSpacing,
              ),
              child: const CustomText(
                text: "COD",
                textStyle: AppTextStyles.labelMedium,
                color: Colors.white,
              ),
            ),
            AppSpacing.horizontal(AppDimensions.xSmallSpacing),
            CustomText(
              text: "${StringUtils.formatCurrency(package.cod)} VNĐ",
              textStyle: AppTextStyles.titleMedium,
              bold: true,
              color: colorScheme.onSurface,
            ),
          ],
        ),
        AppSpacing.vertical(AppDimensions.xSmallSpacing),
        RouteAddress(package: package),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onConfirmed,
          child: Padding(
            padding: const EdgeInsets.only(
              top: AppDimensions.xSmallSpacing,
              right: AppDimensions.xSmallSpacing,
            ),
            child: CustomText(
              text: "receive_package".tr(),
              textStyle: AppTextStyles.labelLarge,
              color: colorScheme.primary,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
