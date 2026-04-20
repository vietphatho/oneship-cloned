import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class DashboardGeneralInfoCard extends StatefulWidget {
  final String title;
  final String? data;
  final String? iconPath;
  final void Function()? onPressed;

  const DashboardGeneralInfoCard({
    super.key,
    this.iconPath,
    required this.title,
    this.data,
    this.onPressed,
  });

  @override
  State<DashboardGeneralInfoCard> createState() =>
      _DashboardGeneralInfoCardState();
}

class _DashboardGeneralInfoCardState extends State<DashboardGeneralInfoCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);

    return CustomAnimatedPressableWidget(
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          if (isDarkMode) {
            return ShaderMask(
              shaderCallback: (Rect bounds) {
                return LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.appColor.valueOpacity(0.2),
                    AppColors.appColor,
                    AppColors.appColor.valueOpacity(0.2),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                  transform: _SlidingGradientTransform(_ctrl.value * 2 - 1),
                ).createShader(bounds);
              },
              blendMode: BlendMode.srcATop,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.smallRadius,
                  ),
                  border: Border.all(
                    color: Colors.white, // màu này sẽ bị gradient che phủ
                    width: 1,
                  ),
                  color: Colors.transparent, // nền trong suốt hoàn toàn
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.xxSmallSpacing,
                  vertical: AppDimensions.xSmallSpacing,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.smallRadius - 1,
                    ),
                    color: Colors.transparent, // nền trong suốt hoàn toàn
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (widget.iconPath != null) ...[
                        SvgPicture.asset(
                          widget.iconPath!,
                          width: AppDimensions.largeIconSize,
                          colorFilter: const ColorFilter.mode(
                            AppColors.accentColor2,
                            BlendMode.srcIn,
                          ),
                        ),
                        AppSpacing.vertical(AppDimensions.xSmallSpacing),
                      ],
                      CustomText(
                        text: widget.title.tr(),
                        textStyle: AppTextStyles.bodySmall,
                        color: AppColors.neutral5,
                      ),
                      AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                      CustomText(
                        text: widget.data ?? "--",
                        textStyle: AppTextStyles.titleLarge,
                        color: AppColors.secondaryDark,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimensions.smallRadius),
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  AppColors.appColor.valueOpacity(0.2),
                  AppColors.appColor,
                  AppColors.appColor.valueOpacity(0.2),
                ],
                stops: const [0.0, 0.5, 1.0],
                transform: _SlidingGradientTransform(_ctrl.value * 2 - 1),
              ),
            ),
            padding: const EdgeInsets.all(1),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.xSmallSpacing,
                vertical: AppDimensions.xSmallSpacing,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  AppDimensions.smallRadius - 1,
                ),
                color: AppTheme.getColorScheme(context).surface,
              ),
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.iconPath != null) ...[
                    SvgPicture.asset(
                      widget.iconPath!,
                      width: AppDimensions.largeIconSize,
                      colorFilter: ColorFilter.mode(
                        isDarkMode
                            ? AppColors.accentColor2
                            : AppColors.neutral6,
                        BlendMode.srcIn,
                      ),
                    ),
                    AppSpacing.vertical(AppDimensions.xSmallSpacing),
                  ],
                  CustomText(
                    text: widget.title.tr(),
                    textStyle: AppTextStyles.bodySmall,
                    color: AppColors.neutral5,
                  ),
                  AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                  CustomText(
                    text: widget.data ?? "--",
                    textStyle: AppTextStyles.titleLarge,
                    color:
                        isDarkMode
                            ? AppColors.secondaryDark
                            : AppColors.secondary,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  const _SlidingGradientTransform(this.slidePercent);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slidePercent, 0.0, 0.0);
  }
}
