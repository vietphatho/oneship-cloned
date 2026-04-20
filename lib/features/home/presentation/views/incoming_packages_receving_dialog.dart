import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/routes/app_navigator.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_state.dart';
import 'package:oneship_mobile/features/home/presentation/views/incoming_multi_packages_view.dart';
import 'package:oneship_mobile/features/home/presentation/views/incoming_single_package_view.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/timer_controller.dart';

class IncomingPackagesRecevingDialog {
  /// this is timer controller of the FIRST PACKAGE - then transit to multi packages view
  static TimerController? _sharedController;
  static bool _isShowing = false;
  static bool get isShowing => _isShowing;

  static Future show(BuildContext context) {
    final PackageAssignmentBloc _pkgAssignmentBloc = getIt.get();

    List<AssignedPackage> assignedPackages =
        _pkgAssignmentBloc.availableAssignedPkgs;

    if (assignedPackages.length > 1 || assignedPackages.isEmpty && _isShowing) {
      return Future.value();
    }

    // create a single controller for the currently focused package
    final AssignedPackage initial = assignedPackages.first;
    _sharedController ??= TimerController(
      id: initial.id!,
      timeoutSeconds: initial.getRemainingTimeOut(),
    );

    if (CustomDialog.isShowLoading) {
      CustomDialog.hideLoadingDialog(context);
    }

    return CustomDialog.showDefaultDialog(
      AppNavigator.globalContext,
      child: PopScope(
        canPop: false,
        child: BlocConsumer(
          bloc: _pkgAssignmentBloc,
          buildWhen: (_, state) => state is PackageAsmtIncomingAssignedState,
          // ||
          // state is DeliveryAssignedPackageTimeOutState,
          listenWhen: (_, state) => state is PackageAsmtTimeOutState,
          listener: (context, state) {
            if (state is PackageAsmtTimeOutState &&
                state.isAllTimeOut &&
                Navigator.canPop(context)) {
              // close pop up
              Navigator.pop(context);
            }
          },
          builder: (context, state) {
            final currentPackages = _pkgAssignmentBloc.availableAssignedPkgs;
            _isShowing = true;

            return Material(
              color: Colors.transparent,
              child: Align(
                alignment: Alignment.center,
                child: AnimatedSize(
                  duration: Constant.assignedPkgSwitchTransitionDur,
                  curve: Curves.easeInOut,
                  alignment: Alignment.center,
                  child: AnimatedSwitcher(
                    duration: Constant.assignedPkgSwitchTransitionDur,
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: Tween(begin: 0.95, end: 1.0).animate(animation),
                        child: FadeTransition(opacity: animation, child: child),
                      );
                    },
                    child:
                        currentPackages.length == 1
                            ? IncomingSinglePackageView(
                              key: ValueKey(
                                'single_${currentPackages.first.id}',
                              ),
                              package: currentPackages.first,
                              onCanceled:
                                  _pkgAssignmentBloc.rejectAssignedPackage,
                              onTimeout:
                                  _pkgAssignmentBloc.onAssignedPackageTimeOut,
                              onSelected:
                                  _pkgAssignmentBloc.acceptAssignedPackage,
                              countDownController: _sharedController,
                            )
                            : IncomingMultiPackagesView(
                              key: const ValueKey('multi_view'),
                              firstTimerController: _sharedController,
                              onCanceledAll:
                                  _pkgAssignmentBloc.rejectAllAssignedPackages,
                              onSelected:
                                  _pkgAssignmentBloc.acceptAssignedPackage,
                            ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ).whenComplete(() {
      _sharedController = null;
      _isShowing = false;
    });
  }
}
