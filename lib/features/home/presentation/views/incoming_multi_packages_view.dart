import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/assigned_package.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_state.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/brief_assigned_package_item.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/timer_controller.dart';

class IncomingMultiPackagesView extends StatefulWidget {
  /// Timer controller of the package transiting from Single view
  final TimerController? firstTimerController;

  final Function(AssignedPackage package)? onSelected;
  final Function()? onCanceledAll;

  const IncomingMultiPackagesView({
    super.key,
    this.onSelected,
    this.onCanceledAll,
    this.firstTimerController,
  });

  @override
  State<IncomingMultiPackagesView> createState() =>
      _IncomingMultiPackagesViewState();
}

class _IncomingMultiPackagesViewState extends State<IncomingMultiPackagesView> {
  final PackageAssignmentBloc _pkgAssignmentBloc = getIt.get();

  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final List<AssignedPackage> _items = [];

  final Map<String, TimerController> _localControllers = {};
  Timer? _debounce;

  String? expandedPackage;

  @override
  void initState() {
    super.initState();
    _items.addAll(_pkgAssignmentBloc.availableAssignedPkgs);
  }

  @override
  void dispose() {
    for (final c in _localControllers.values) {
      c.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocConsumer(
      bloc: _pkgAssignmentBloc,
      listener: _handleListener,
      buildWhen:
          (_, state) =>
              state is PackageAsmtTimeOutState ||
              state is PackageAsmtIncomingAssignedState,
      builder: (context, state) {
        return IntrinsicHeight(
          child: Container(
            margin: AppDimensions.mediumPaddingAll,
            alignment: Alignment.topLeft,
            decoration: const BoxDecoration(
              color: AppColors.green800,
              borderRadius: AppDimensions.largeBorderRadius,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.smallSpacing,
                    horizontal: AppDimensions.mediumSpacing,
                  ),
                  child: CustomText(
                    text: "shopping_bag".tr(),
                    textStyle: AppTextStyles.titleLarge,
                    color: Colors.white,
                  ),
                ),
                Container(
                  padding: AppDimensions.mediumPaddingAll,
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: AppDimensions.largeBorderRadius,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text: "select_one_package".tr(),
                            textStyle: AppTextStyles.bodyMedium,
                            color: colorScheme.onSurface,
                          ),
                          CustomText(
                            text:
                                "${"total".tr()}: ${_pkgAssignmentBloc.availableAssignedPkgs.length}",
                            textStyle: AppTextStyles.bodyMedium,
                            color: AppColors.neutral6,
                          ),
                        ],
                      ),
                      AppSpacing.vertical(AppDimensions.mediumSpacing),
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: AnimatedList.separated(
                          key: _listKey,
                          initialItemCount: _items.length,
                          padding: EdgeInsets.zero,
                          itemBuilder: (context, index, animation) {
                            final pkg = _items[index];

                            // reuse shared controller if provided, otherwise reuse/create a local controller once
                            final pkgController =
                                (widget.firstTimerController != null &&
                                        widget.firstTimerController!.id ==
                                            pkg.id)
                                    ? widget.firstTimerController
                                    : _localControllers.putIfAbsent(
                                      pkg.id!,
                                      () => TimerController(
                                        id: pkg.id!,
                                        timeoutSeconds: pkg.timeoutSeconds,
                                        // if you have package.assignedAt, pass it to keep continuity
                                      ),
                                    );

                            // animate entrance with size/fade
                            return SizeTransition(
                              sizeFactor: animation,
                              axis: Axis.vertical,
                              axisAlignment: -1.0,
                              child: BriefAssignedPackageItem(
                                key: ValueKey(pkg.id),
                                package: pkg,
                                onSelected: () => widget.onSelected?.call(pkg),
                                onTimeOut:
                                    _pkgAssignmentBloc.onAssignedPackageTimeOut,
                                isExpanded: expandedPackage == pkg.id,
                                onExpandedChanged: _onExpandedChanged,
                                timerController: pkgController,
                              ),
                            );
                          },
                          separatorBuilder:
                              (
                                BuildContext context,
                                int index,
                                Animation<double> animation,
                              ) => const Divider(),
                          removedSeparatorBuilder:
                              (
                                BuildContext context,
                                int index,
                                Animation<double> animation,
                              ) => const SizedBox(),
                        ),
                      ),
                      AppSpacing.vertical(AppDimensions.mediumSpacing),
                      // CustomButton.secondaryButton(
                      //   label: "reject_all".tr(),
                      //   onPressed: () {
                      //     Navigator.pop(context);
                      //     widget.onCanceledAll?.call();
                      //   },
                      // ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onExpandedChanged(bool expanded, String packageId) {
    if (expanded) {
      setState(() {
        expandedPackage = packageId;
      });
    }
  }

  void _handleListener(BuildContext context, PackageAssignmentState state) {
    if (state is PackageAsmtTimeOutState ||
        state is PackageAsmtIncomingAssignedState) {
      _debounce?.cancel();
      _debounce = Timer(
        const Duration(milliseconds: 80),
        () => _applyNewList(_pkgAssignmentBloc.availableAssignedPkgs),
      );
    }
  }

  void _applyNewList(List<AssignedPackage> newList) {
    // snapshot ids before changes
    final newIds = newList.map((e) => e.id).toList();

    // Removals: remove from end to start to keep indices valid
    for (int i = _items.length - 1; i >= 0; i--) {
      final id = _items[i].id;
      if (!newIds.contains(id)) {
        final removed = _items.removeAt(i);
        final listState = _listKey.currentState;
        if (listState != null) {
          listState.removeItem(
            i,
            (context, animation) => SizeTransition(
              sizeFactor: animation,
              axis: Axis.vertical,
              axisAlignment: -1.0,
              child: BriefAssignedPackageItem(
                key: ValueKey(removed.id),
                package: removed,
                onTimeOut: _pkgAssignmentBloc.onAssignedPackageTimeOut,
                isExpanded: false,
              ),
            ),
            duration: Constant.tweenTransitionDur,
          );
        }
      }
    }

    // Insertions: insert in order according to newList
    for (int i = 0; i < newList.length; i++) {
      final id = newList[i].id;
      final exists = _items.any((e) => e.id == id);
      if (!exists) {
        _insertItemToListView(i, newList[i]);
      }
    }

    // Reorder existing items to follow newList order without animation
    // final ordered = <PackageAssignedResult>[];
    // for (final id in newIds) {
    //   final found = _items.where((e) => e.packageId == id);
    //   if (found.isNotEmpty) ordered.add(found.first);
    // }
    // // replace current list with ordered (keeps the same instances already in _items)
    // _items
    //   ..clear()
    //   ..addAll(ordered);
  }

  void _insertItemToListView(
    int index,
    AssignedPackage element, {
    int retry = 3,
  }) async {
    try {
      final insertIndex = index.clamp(0, _items.length);
      _listKey.currentState!.insertItem(
        insertIndex,
        duration: Constant.tweenTransitionDur,
      );
      _items.insert(insertIndex, element);
    } catch (e) {
      if (retry <= 1) {
        AppLogger().log("insert assigned package error", detail: e);
        return;
      } else {
        await Future.delayed(const Duration(milliseconds: 50));
        _insertItemToListView(index, element, retry: retry - 1);
      }
    }
  }
}
