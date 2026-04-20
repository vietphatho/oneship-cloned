import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_empty_data_widget.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class CustomListViewRefresher extends StatelessWidget {
  const CustomListViewRefresher({
    super.key,
    required this.controller,
    required this.itemBuilder,
    required this.itemCount,
    this.enablePullDown = true,
    this.enablePullUp = false,
    this.onRefresh,
    this.onLoading,
    this.separatorBuilder,
  });

  final RefreshController controller;
  final Widget? Function(BuildContext context, int index) itemBuilder;
  final Widget Function(BuildContext context, int index)? separatorBuilder;
  final int itemCount;

  final bool enablePullDown;
  final bool enablePullUp;
  final void Function()? onRefresh;
  final void Function()? onLoading;

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      controller: controller,
      physics: const BouncingScrollPhysics(),
      enablePullDown: enablePullDown,
      enablePullUp: enablePullUp,
      onRefresh: onRefresh,
      onLoading: onLoading,
      header: WaterDropHeader(
        waterDropColor: AppColors.appColor,
        refresh: const SizedBox(
          width: AppDimensions.mediumIconSize,
          height: AppDimensions.mediumIconSize,
          child: CircularProgressIndicator(
            strokeWidth: 4,
            color: AppColors.appColor,
            strokeCap: StrokeCap.round,
          ),
        ),
        complete: const Icon(
          CupertinoIcons.check_mark_circled_solid,
          color: AppColors.green,
        ),
        failed: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_rounded,
              color: AppColors.expenseRed,
              size: AppDimensions.smallIconSize,
            ),
            AppSpacing.horizontal(AppDimensions.xSmallSpacing),
            CustomText(
              text: "error".tr(),
              textStyle: AppTextStyles.bodySmall,
              color: AppColors.expenseRed,
            ),
          ],
        ),
      ),
      footer: CustomFooter(
        height: 72,
        builder: (context, mode) {
          final currentMode = mode ?? LoadStatus.loading;
          return AnimatedSwitcher(
            duration: Durations.short4,
            reverseDuration: Durations.long1,
            switchInCurve: Curves.easeIn,
            switchOutCurve: Curves.easeOut,
            transitionBuilder:
                (child, animation) =>
                    FadeTransition(opacity: animation, child: child),
            child: _CustomFooter(key: ValueKey(currentMode), mode: currentMode),
          );
        },
      ),
      child:
          itemCount == 0
              ? const SizedBox.expand(
                child: Center(child: CustomEmptyDataWidget()),
              )
              : ListView.separated(
                padding: AppDimensions.mediumPaddingAll,
                itemBuilder: itemBuilder,
                itemCount: itemCount,
                separatorBuilder:
                    separatorBuilder ?? (_, __) => const SizedBox(),
              ),
    );
  }
}

/* ------------------
   Footer child widgets
   ------------------ */

class _CustomFooter extends StatelessWidget {
  const _CustomFooter({super.key, required this.mode});

  final LoadStatus mode;

  @override
  Widget build(BuildContext context) {
    switch (mode) {
      case LoadStatus.loading:
        return const _FooterLoading();
      case LoadStatus.failed:
        return const _FooterFailed();
      case LoadStatus.noMore:
        return const _FooterNoMore();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _FooterLoading extends StatelessWidget {
  const _FooterLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: AppDimensions.mediumIconSize,
        height: AppDimensions.mediumIconSize,
        child: CircularProgressIndicator(
          strokeWidth: 4,
          color: AppColors.appColor,
          strokeCap: StrokeCap.round,
        ),
      ),
    );
  }
}

class _FooterFailed extends StatelessWidget {
  const _FooterFailed();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: AppDimensions.largeIconSize,
          child: Image.asset(
            "assets/images/waypoint_fail.png",
            color: AppColors.neutral7,
          ),
        ),
        AppSpacing.vertical(AppDimensions.xSmallSpacing),
        const CustomText(
          text: "Tải thất bại, kéo lên để thử lại",
          textStyle: AppTextStyles.bodySmall,
          color: AppColors.expenseRed,
        ),
      ],
    );
  }
}

class _FooterNoMore extends StatelessWidget {
  const _FooterNoMore();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: AppDimensions.largeIconSize,
          child: Image.asset(
            "assets/images/empty_list.png",
            color: AppColors.neutral7,
          ),
        ),
        AppSpacing.vertical(AppDimensions.xSmallSpacing),
        const CustomText(
          text: "Không còn dữ liệu",
          textStyle: AppTextStyles.bodySmall,
          color: AppColors.neutral6,
        ),
      ],
    );
  }
}
