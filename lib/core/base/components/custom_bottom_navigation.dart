import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_text_style.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomBottomNavigation extends StatelessWidget {
  final List<BottomNavItem> items;
  final Function(int index) onTap;
  final int currentIndex;
  const CustomBottomNavigation({
    super.key,
    required this.items,
    required this.onTap,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);
    var colorScheme = AppTheme.getColorScheme(context);

    return Container(
      padding: AppDimensions.smallPaddingAll,
      decoration: BoxDecoration(
        color:
            isDarkMode
                ? AppColors.bottomNavBarBackgroundDark
                : AppColors.bottomNavBarBackground,
        // borderRadius: const BorderRadius.only(
        //   topLeft: Radius.circular(16),
        //   topRight: Radius.circular(16),
        // ),
        boxShadow: [BoxShadow(color: colorScheme.shadow, blurRadius: 12)],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(
            items.length,
            (index) => Expanded(
              child: CustomAnimatedPressableWidget(
                onTap: () {
                  onTap(index);
                },
                child: Column(
                  children: [
                    Image.asset(
                      items[index].icon,
                      width: 25,
                      height: 25,
                      color:
                          currentIndex == index
                              ? AppColors.appColor
                              : AppColors.grey500,
                    ),
                    CustomText(
                      size: TextSize.text,
                      fontWeight: FontWeight.w500,
                      text: items[index].title,
                      textStyle:
                          currentIndex == index
                              ? AppTextStyles.labelSmall
                              : AppTextStyles.bodySmall,
                      color:
                          currentIndex == index
                              ? AppColors.appColor
                              : AppColors.grey500,
                      bold: currentIndex == index,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
