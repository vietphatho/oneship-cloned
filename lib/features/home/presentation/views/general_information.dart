import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/configuration_management.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/general_information_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/general_information_state.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/average_rating_widget.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/dashboard_general_info_card.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/shipper_detail_rating.dart';

class GeneralInformation extends StatefulWidget {
  const GeneralInformation({super.key});

  @override
  State<GeneralInformation> createState() => _GeneralInformationState();
}

class _GeneralInformationState extends State<GeneralInformation>
    with SingleTickerProviderStateMixin {
  final UserManager _user = getIt<UserManager>();
  final GeneralInformationBloc _generalInformationBloc = getIt.get();
  final HomeBloc _homeBloc = getIt.get();
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _generalInformationBloc.init();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    getIt.get<GeneralInformationBloc>();
    _controller.dispose();
    super.dispose();
  }

  LinearGradient _getGradientBackground(BuildContext context) {
    if (AppTheme.isDarkMode(context)) {
      return const LinearGradient(
        colors: [Color.fromARGB(255, 164, 79, 0), AppColors.backgroundDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomCenter,
      );
    } else {
      return const LinearGradient(
        colors: [Color.fromARGB(255, 255, 229, 205), Colors.white],
        begin: Alignment.topLeft,
        end: Alignment.bottomCenter,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: AppDimensions.mediumPaddingAll,
      decoration: BoxDecoration(gradient: _getGradientBackground(context)),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const _AnimatedItem(
                          beginOffset: Offset(-0.5, -0.5),
                          delay: Duration(milliseconds: 400),
                          child: CustomAvatar(
                            size: AppDimensions.defaultAvatarRadius * 1.5,
                          ),
                        ),
                        AppSpacing.horizontal(AppDimensions.smallSpacing),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _AnimatedItem(
                              beginOffset: const Offset(0.5, -0.5),
                              delay: const Duration(milliseconds: 200),
                              child: CustomText(
                                text:
                                    "${"hello".tr()} ${FunctionUtils.formatLastName(_user.currentUser?.userNicename) ?? _user.currentUser?.userLogin}",
                                bold: true,
                                size: TextSize.h4,
                              ),
                            ),
                            AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                            _AnimatedItem(
                              beginOffset: const Offset(0.5, -0.5),
                              delay: const Duration(milliseconds: 200),
                              child: BlocBuilder<
                                GeneralInformationBloc,
                                GeneralInformationState
                              >(
                                bloc: _generalInformationBloc,
                                builder: (context, state) {
                                  return AverageRatingWidget(
                                    averageRating:
                                        _generalInformationBloc
                                            .ratingDetail
                                            ?.avgRating,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    AppSpacing.vertical(AppDimensions.largeSpacing),
                    BlocBuilder<
                      GeneralInformationBloc,
                      GeneralInformationState
                    >(
                      bloc: _generalInformationBloc,
                      builder: (context, state) {
                        return Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // DashboardGeneralInfoCard("total_distance", "--"),
                                // AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                                if (ConfigurationManagement
                                    .incomeVisibility) ...[
                                  Expanded(
                                    child: _AnimatedItem(
                                      beginOffset: const Offset(-0.25, -0.25),
                                      delay: const Duration(milliseconds: 200),
                                      child: DashboardGeneralInfoCard(
                                        title: "total_income",
                                        data:
                                            _generalInformationBloc.totalIncome,
                                        iconPath: ImagePath.iconMoney1,
                                        onPressed: _onTotalIncomeTapped,
                                      ),
                                    ),
                                  ),
                                  AppSpacing.horizontal(
                                    AppDimensions.xSmallSpacing,
                                  ),
                                ],
                                Expanded(
                                  child: _AnimatedItem(
                                    beginOffset: const Offset(0.25, -0.25),
                                    delay: const Duration(milliseconds: 200),
                                    child: DashboardGeneralInfoCard(
                                      title: "total_order",
                                      data: _generalInformationBloc.totalOrders,
                                      iconPath: ImagePath.iconPackage,
                                      onPressed: _onTotalOrdersTapped,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            AppSpacing.vertical(AppDimensions.xSmallSpacing),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: _AnimatedItem(
                                    beginOffset: const Offset(-0.25, 0),
                                    child: DashboardGeneralInfoCard(
                                      title: "total_distance",
                                      data:
                                          _generalInformationBloc.totalDistance,
                                      iconPath: ImagePath.iconLocation,
                                    ),
                                  ),
                                ),
                                AppSpacing.horizontal(
                                  AppDimensions.xSmallSpacing,
                                ),
                                Expanded(
                                  child: _AnimatedItem(
                                    beginOffset: const Offset(0.25, 0),
                                    child: DashboardGeneralInfoCard(
                                      title: "total_operating_time",
                                      data:
                                          _generalInformationBloc
                                              .totalActiveTime,
                                      iconPath: ImagePath.iconClock,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    const _AnimatedItem(
                      beginOffset: Offset(0, 0.25),
                      child: ShipperDetailRatingSession(),
                    ),
                    // AppSpacing.vertical(AppDimensions.mediumSpacing),
                    // CustomText(
                    //   text: "select_working_time".tr(),
                    //   size: TextSize.h4,
                    //   bold: true,
                    // ),
                  ],
                ),
              ),
            ),
            _AnimatedItem(
              beginOffset: const Offset(0, 0.5),
              delay: const Duration(milliseconds: 400),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: CustomButton.primaryButton(
                  label: "start_trip".tr(),
                  onPressed: () {
                    _homeBloc.changeOnlineStatus(true);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onTotalIncomeTapped() {
    Navigator.pushNamed(context, PathRoutes.incomeStatisticReportPage);
  }

  void _onTotalOrdersTapped() {
    Navigator.pushNamed(context, PathRoutes.ordersHistoryPage);
  }
}

class _AnimatedItem extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Offset beginOffset;

  const _AnimatedItem({
    required this.child,
    this.delay = Duration.zero,
    this.beginOffset = Offset.zero,
  });

  @override
  State<_AnimatedItem> createState() => _AnimatedItemState();
}

class _AnimatedItemState extends State<_AnimatedItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  final Duration _defaultDelay = const Duration(milliseconds: 400);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _scaleAnimation = Tween<double>(
      begin: 1.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _slideAnimation = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(
      Duration(
        milliseconds:
            _defaultDelay.inMilliseconds + widget.delay.inMilliseconds,
      ),
      () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: SlideTransition(
            position: _slideAnimation,
            child: Opacity(opacity: _opacityAnimation.value, child: child),
          ),
        );
      },
    );
  }
}
