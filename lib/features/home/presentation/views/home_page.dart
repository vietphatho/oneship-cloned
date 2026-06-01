import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_state.dart';
import 'package:oneship_mobile/features/home/presentation/views/general_information.dart';
import 'package:oneship_mobile/features/home/presentation/views/shipper_working_view.dart';
import 'package:oneship_mobile/features/map/presentation/bloc/map_bloc.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeBloc _homeBloc = getIt<HomeBloc>();
  final DeliveryBloc _deliveryBloc = getIt.get();
  final PackageAssignmentBloc _pkgAssignmentBloc = getIt.get();
  final MapBloc _mapBloc = getIt.get();

  int currentIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.getColorScheme(context).background,
      child: BlocConsumer<HomeBloc, HomeState>(
        bloc: _homeBloc,
        listener: _handleListener,
        builder: (context, state) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child:
                currentIndex == 0
                    ? const GeneralInformation(key: ValueKey('general_info'))
                    : const ShipperWorkingView(
                      key: ValueKey('shipper_working_view'),
                    ),
          );
        },
      ),
    );
  }

  void _handleListener(BuildContext context, state) {
    if (state is HomeConnectionState) {
      switch (state.resource.state) {
        case Result.error:
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          _mapBloc.stopCompassListener();
          break;
        case Result.success:
          if (state.resource.data == true) {
            if (currentIndex != 1) {
              setState(() => currentIndex = 1);
            }
            _mapBloc
              ..setTrackingMode(TrackingMode.idle)
              ..listenCompass();
            _deliveryBloc.checkActivePackage();
            _pkgAssignmentBloc.checkIncompletedPkg();
            WakelockPlus.enable();
          } else {
            _mapBloc
              ..stopLocationListener()
              ..stopCompassListener();
            _deliveryBloc.resetDelivery();
            _pkgAssignmentBloc.reset();
            WakelockPlus.disable();
          }
          break;
        default:
      }
    } else if (state is HomeCheckedUserProfileState) {
      var data = state.data;
      if (data?.isFull == false) {
        data!;
        CustomDialog.showQuestionDialog(
          context,
          title: "lack_of_information",
          message: "provide_information_description".tr(),
          positiveButtonText: "provide_information",
          negativeButtonText: "skip",
          onPositiveTapped: () {
            final routes = [
              if (!data.hasNationalId && !data.hasDrivingLicense)
                PathRoutes.personalInformation,
              if (!data.hasNationalId) PathRoutes.updateIDCard,
              if (!data.hasDrivingLicense) PathRoutes.updateLicenseDriver,
              if (!data.hasUserRelationship) PathRoutes.contactInformation,
              if (!data.hasPaymentCard) PathRoutes.updateBankAccount,
            ];
            if (routes.isNotEmpty) {
              Navigator.pushNamed(context, routes.first);
            }
          },
        );
      } else if (!state.isActivated) {
        CustomDialog.showErrorDialog(
          context,
          title: "account_pending",
          message: "account_pending_description",
        );
      }
    }
  }
}
