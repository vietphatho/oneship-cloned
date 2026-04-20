import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/app_version_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/liquid_glass_view.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/base/views/export_logs_dialog.dart';
import 'package:oneship_mobile/core/constants/configuration_management.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:oneship_mobile/features/home/data/consts/home_enum.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/average_rating_widget.dart';

class HomeDrawer extends StatefulWidget {
  const HomeDrawer({super.key});

  @override
  State<HomeDrawer> createState() => _HomeDrawerState();
}

class _HomeDrawerState extends State<HomeDrawer> {
  List<DrawerMenuItem> _items = List.from(DrawerMenuItem.values);
  late List<Widget> _itemsWidget;

  @override
  void initState() {
    super.initState();
    if (!ConfigurationManagement.incomeVisibility) {
      _items.remove(DrawerMenuItem.wallet);
    }
    _itemsWidget = _items.map((e) => _DrawerItem(menu: e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final UserManager user = getIt.get();

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.8,
      backgroundColor: AppTheme.isDarkMode(context) ? Colors.transparent : null,
      child: LiquidGlassView(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: AppDimensions.mediumPaddingAll,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const CustomAvatar(size: AppDimensions.mediumIconSize * 3),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text:
                              "${"hello".tr()} ${FunctionUtils.formatLastName(user.currentUser?.userNicename) ?? user.currentUser?.userLogin}",
                          bold: true,
                          textStyle: AppTextStyles.bodyLarge,
                          color:
                              AppTheme.getColorScheme(context).onSurfaceVariant,
                        ),
                        AppSpacing.vertical(AppDimensions.xxxSmallSpacing),
                        CustomText(
                          text: "${user.currentUser?.userLogin}",
                          textStyle: AppTextStyles.bodyMedium,
                          color:
                              AppTheme.isDarkMode(context)
                                  ? AppColors.neutral8
                                  : AppColors.neutral5,
                        ),
                        AppSpacing.vertical(AppDimensions.xxxSmallSpacing),
                        AverageRatingWidget(
                          averageRating: user.ratingDetail?.avgRating,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(color: AppColors.grey200.withAlpha(50)),
              Padding(
                padding: const EdgeInsets.only(
                  left: AppDimensions.mediumSpacing,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _itemsWidget,
                ),
              ),
              Divider(color: AppColors.grey200.withAlpha(50)),
              const Padding(
                padding: AppDimensions.mediumPaddingHorizontal,
                child: _LogOutButton(),
              ),
              const Spacer(),
              const AppVersionWidget(),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({required this.menu});

  final DrawerMenuItem menu;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (menu == DrawerMenuItem.exportLog) {
          ExportLogsDialog.show(context);
          return;
        }
        Navigator.pushNamed(context, menu.pathRoute);
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: AppDimensions.smallPaddingVertical,
        width: double.maxFinite,
        child: Row(
          children: [
            SvgPicture.asset(
              menu.iconPath,
              width: AppDimensions.mediumIconSize,
              colorFilter: ColorFilter.mode(
                AppTheme.isDarkMode(context)
                    ? AppColors.accentColor2
                    : AppColors.accentColor1,
                BlendMode.srcIn,
              ),
            ),
            AppSpacing.horizontal(AppDimensions.xSmallSpacing),
            CustomText(
              text: menu.name.tr(),
              textStyle: AppTextStyles.bodyLarge,
              fontWeight: FontWeight.w500,
              color: AppTheme.getColorScheme(context).onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _LogOutButton extends StatelessWidget {
  const _LogOutButton();

  @override
  Widget build(BuildContext context) {
    final AuthBloc authBloc = getIt.get();

    return BlocListener(
      bloc: authBloc,
      listenWhen: (previous, current) => current is AuthLogOutState,
      listener: _handleListener,
      // child: CustomButton.secondaryButton(
      //   label: "log_out".tr(),
      //   onPressed: () {
      //     CustomDialog.showQuestionDialog(
      //       context,
      //       message: "log_out_confirm".tr(),
      //       title: "log_out",
      //       onPositiveTapped: _authBloc.logOut,
      //     );
      //   },
      // ),
      child: GestureDetector(
        onTap: () {
          CustomDialog.showQuestionDialog(
            context,
            message: "log_out_confirm".tr(),
            title: "log_out",
            onPositiveTapped: authBloc.logOut,
          );
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: AppDimensions.smallPaddingVertical,
          width: double.maxFinite,
          child: Row(
            children: [
              // SvgPicture.asset(
              //   menu.iconPath,
              //   width: AppDimensions.mediumIconSize,
              //   color: AppColors.accentColor1,
              // ),
              const Icon(
                CupertinoIcons.escape,
                size: AppDimensions.mediumIconSize,
                color: AppColors.expenseRed,
              ),
              AppSpacing.horizontal(AppDimensions.xSmallSpacing),
              CustomText(
                text: "log_out".tr(),
                textStyle: AppTextStyles.bodyLarge,
                fontWeight: FontWeight.w500,
                color: AppTheme.getColorScheme(context).onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, AuthState state) {
    if (state is AuthLogOutState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          FunctionUtils.handleAfterLogOut();
          Navigator.pushNamedAndRemoveUntil(
            context,
            PathRoutes.loginPage,
            (_) => false,
          );
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    }
  }
}
