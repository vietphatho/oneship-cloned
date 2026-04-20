import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';

class CustomBottomSheet {
  static Future<void> show(
    BuildContext context, {
    Widget? child,
    EdgeInsetsGeometry? padding,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder:
          (context) => _CustomBottomSheetView(padding: padding, child: child),
    );
  }
}

class _CustomBottomSheetView extends StatelessWidget {
  const _CustomBottomSheetView({this.child, this.padding});

  final Widget? child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.maxFinite,
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.appColor,
            width: AppDimensions.smallSpacing,
          ),
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.xxLargeRadius),
          topRight: Radius.circular(AppDimensions.xxLargeRadius),
        ),
      ),
      padding: padding,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => Navigator.pop(context, true),
                icon: const Icon(
                  CupertinoIcons.clear,
                  size: AppDimensions.smallIconSize,
                ),
              ),
            ),
            child ?? const SizedBox(),
          ],
        ),
      ),
    );
  }
}
