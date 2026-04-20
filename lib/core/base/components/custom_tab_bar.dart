import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomTabBar extends StatelessWidget {
  final TabController tabController;
  final List<Widget> tabs;
  const CustomTabBar({
    super.key,
    required this.tabs,
    required this.tabController,
  });

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Container(
      height: AppDimensions.tabBarHeight,
      padding: const EdgeInsets.all(AppDimensions.xxSmallSpacing),
      decoration: BoxDecoration(
        color: isDarkMode ? AppColors.neutral4 : AppColors.neutral8,
        borderRadius: AppDimensions.mediumBorderRadius,
      ),
      child: TabBar(controller: tabController, tabs: tabs),
    );
  }
}
