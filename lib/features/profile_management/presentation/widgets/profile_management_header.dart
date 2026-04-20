import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/configuration_management.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/data/consts/profile_management_enum.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_bloc.dart';

class ProfileManagementHeader extends StatefulWidget {
  const ProfileManagementHeader({super.key});

  @override
  State<ProfileManagementHeader> createState() =>
      _ProfileManagementHeaderState();
}

class _ProfileManagementHeaderState extends State<ProfileManagementHeader> {
  List<ProfileHeaderItem> _headerItems = List.from(ProfileHeaderItem.values);
  late List<Widget> _itemWidgets;

  @override
  void initState() {
    super.initState();
    if (!ConfigurationManagement.incomeVisibility) {
      _headerItems.remove(ProfileHeaderItem.payment);
    }
    _itemWidgets =
        _headerItems
            .map(
              (e) => Expanded(
                child: _ProfileHeaderItemWidget(
                  item: e,
                  onTap: () => _onItemTapped(e),
                ),
              ),
            )
            .toList();
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppDimensions.mediumBorderRadius,
        border: Border.all(color: colorScheme.outline),
      ),
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.mediumRadius,
        horizontal: AppDimensions.mediumSpacing,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: _itemWidgets,
      ),
    );
  }

  void _onItemTapped(ProfileHeaderItem item) {
    if (item == ProfileHeaderItem.helpDesk) {
      final SplashBloc _splashBloc = getIt.get();
      var hotline = _splashBloc.state.systemConfig.data?.companyHotline;

      NativeService.openDialer(hotline ?? Constant.tpSwitchBoard);
      return;
    }
    Navigator.pushNamed(context, item.pathRoute);
  }
}

class _ProfileHeaderItemWidget extends StatelessWidget {
  const _ProfileHeaderItemWidget({required this.item, this.onTap});

  final ProfileHeaderItem item;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SvgPicture.asset(
            item.iconPath,
            width: AppDimensions.getScreenWidth() * 0.07,
            colorFilter: ColorFilter.mode(
              colorScheme.onSurface,
              BlendMode.srcIn,
            ),
          ),
          AppSpacing.vertical(AppDimensions.xSmallSpacing),
          CustomText(
            text: item.label.tr(),
            textStyle: AppTextStyles.labelMedium,
            textAlign: TextAlign.center,
            color: colorScheme.onSurface,
          ),
        ],
      ),
    );
  }
}
