import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/const/package_enum.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/home/data/controller/map_controller/tsp_map_controller.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_state.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/connecting_icon.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/subsequent_pkg_button.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';

class BottomHomeStatus extends StatefulWidget {
  const BottomHomeStatus({super.key});

  @override
  State<BottomHomeStatus> createState() => _BottomHomeStatusState();
}

class _BottomHomeStatusState extends State<BottomHomeStatus> {
  final HomeBloc _homeBloc = getIt<HomeBloc>();
  final DeliveryBloc _deliveryBloc = getIt.get();
  final TspMapController _tspMapController = getIt.get();
  final MapBloc _mapBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      bloc: _homeBloc,
      buildWhen: (_, state) => state is HomeConnectionState,
      builder: (context, state) {
        final resource = state is HomeConnectionState ? state.resource : null;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (resource?.state == Result.loading)
              _loadingWidget()
            else
              Padding(
                padding: AppDimensions.mediumPaddingHorizontal,
                child:
                    !_homeBloc.isSocketConnected
                        ? _ConnectButton(onChange: _onConnectSocketPressed)
                        : Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ConnectingIcon(
                              size: AppDimensions.mediumIconSize * 2,
                              onTap: _onDisconnectSocketPressed,
                            ),
                            _mapButton(),
                          ],
                        ),
              ),
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
            if (!_deliveryBloc.packageStatus.hasPackage)
              _ActiveStatusButton(
                isConnect: _homeBloc.isSocketConnected,
                onTap:
                    _homeBloc.isSocketConnected
                        ? _onDisconnectSocketPressed
                        : _onConnectSocketPressed,
              ),
          ],
        );
      },
    );
  }

  bool _isReadyForActivation() {
    final userManager = getIt<UserManager>();
    final doc = userManager.documentResult;
    final status = userManager.currentUser?.userStatus;

    return doc != null && doc.isFull && status == UserStatus.ACTIVE;
  }

  Widget _loadingWidget() {
    return Container(
      padding: AppDimensions.xSmallPaddingAll,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: AppDimensions.smallBorderRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const SizedBox(
            width: AppDimensions.mediumIconSize,
            height: AppDimensions.mediumIconSize,
            child: CircularProgressIndicator(strokeWidth: 4),
          ),
          AppSpacing.horizontal(AppDimensions.smallSpacing),
          CustomText(
            text: "connecting".tr(),
            color: AppColors.grey900,
            size: TextSize.text,
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _mapButton() {
    return Column(
      children: [
        if (_deliveryBloc.hasCombinePackage) const SubsequentPkgButton(),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        _MyLocationButton(onTap: _fitCamera),
      ],
    );
  }

  void _fitCamera() {
    // _tspMapController.fitCameraToLocation(
    //   _homeBloc.currentLocation!,
    //   bearing: _homeBloc.lastHeading,
    // );
    _mapBloc.focusMyLocation(
      myLocation: LocationManager.currentLocation!,
      bearing: _mapBloc.state.curHeading,
    );
  }

  void _onConnectSocketPressed() {
    if (!_isReadyForActivation()) return;
    _homeBloc.changeOnlineStatus(true);
  }

  void _onDisconnectSocketPressed() {
    CustomDialog.showQuestionDialog(
      context,
      title: "disconnect".tr(),
      message: "disconnect_description".tr(),
      positiveButtonText: "disconnect".tr(),
      negativeButtonText: "cancel".tr(),
      onPositiveTapped: () {
        _homeBloc.changeOnlineStatus(false);
      },
    );
  }
}

class _ActiveStatusButton extends StatelessWidget {
  const _ActiveStatusButton({required this.isConnect, this.onTap});

  final bool isConnect;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    if (isConnect) return const SizedBox.shrink();

    return InkWell(
      onTap: onTap,
      child: Container(
        margin: AppDimensions.mediumPaddingHorizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.mediumSpacing,
          vertical: AppDimensions.xSmallSpacing,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppDimensions.largeRadius),
          ),
          boxShadow:
              isConnect
                  ? [BoxShadow(color: colorScheme.shadow, blurRadius: 12)]
                  : null,
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(100)),
                color: isConnect ? AppColors.green : AppColors.grey300,
              ),
            ),
            const SizedBox(width: 10),
            CustomText(
              text: isConnect ? "online".tr() : "offline".tr(),
              size: TextSize.text,
              bold: true,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _MyLocationButton extends StatelessWidget {
  final Function()? onTap;
  const _MyLocationButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: AppDimensions.smallPaddingAll,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(100),
          boxShadow: [BoxShadow(color: colorScheme.shadow, blurRadius: 12)],
        ),
        child: const Icon(Icons.my_location, color: AppColors.appColor),
      ),
    );
  }
}

class _ConnectButton extends StatelessWidget {
  final Function() onChange;
  const _ConnectButton({required this.onChange});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChange,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.xSmallSpacing),
        width: AppDimensions.getScreenWidth() / 2.25,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: AppDimensions.smallBorderRadius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Image.asset(ImagePath.connection, width: 25, height: 25),
            CustomText(
              text: "press_to_connect".tr(),
              color: AppColors.grey900,
              size: TextSize.text,
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}
