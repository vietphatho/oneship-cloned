import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_dropdown_menu.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/fail_reasons.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/pickup_order_images_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/camera_preview_package.dart';
import 'package:oneship_mobile/features/delivery/presentation/widgets/pickup_order_images_session.dart';
import 'package:oneship_mobile/features/order_management/data/constants/order_enum.dart';

enum ReportStatus { pending, cancel, postpone }

class ReportErrorOrder extends StatefulWidget {
  const ReportErrorOrder({super.key});

  @override
  State<ReportErrorOrder> createState() => _ReportErrorOrderState();
}

class _ReportErrorOrderState extends State<ReportErrorOrder> {
  ReportStatus _status = ReportStatus.pending;
  String _reasonReturn = "";
  DeliveryReasonEnum? _reasonEnum;

  PageController controller = PageController();

  final PickupOrderImagesBloc _pickupOrderImagesBloc = getIt.get();
  final DeliveryBloc _deliveryBloc = getIt.get();

  @override
  void dispose() {
    // _deliveryBloc.navigateToFirstOrder();
    controller.dispose();
    getIt.resetLazySingleton<PickupOrderImagesBloc>();
    super.dispose();
  }

  void _onReportConfirm() {
    final newStatus =
        _reasonEnum == DeliveryReasonEnum.cancel
            ? ReportStatus.cancel
            : ReportStatus.postpone;
    setState(() => _status = newStatus);
  }

  String _getSuccessTitle() =>
      _status == ReportStatus.cancel
          ? "order_canceled".tr()
          : "notice_of_postponement".tr();

  String _getSuccessDescription() =>
      _status == ReportStatus.cancel
          ? "order_has_been_canceled".tr()
          : "order_has_been_postponed".tr();

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        if (_status != ReportStatus.pending) {
          getIt<DeliveryBloc>().continueDelivery();
          Navigator.popUntil(
            context,
            (route) => route.settings.name == PathRoutes.masterPage,
          );
        }
        return true;
      },
      child: PageView(
        controller: controller,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          BlocListener<DeliveryBloc, DeliveryState>(
            bloc: _deliveryBloc,
            listener: _handleListener,
            child: ScreenMain(
              padding: AppDimensions.mediumPaddingAll,
              appBarTitle: "confirm_cancel_order".tr(),
              isBack: _status == ReportStatus.pending,
              child: Container(
                width: double.infinity,
                padding: AppDimensions.mediumPaddingAll,
                decoration: BoxDecoration(
                  border: Border.all(color: colorScheme.outline),
                  borderRadius: AppDimensions.mediumBorderRadius,
                ),
                child:
                    _status == ReportStatus.pending
                        ? _ReportPending(
                          reasonType: _reasonEnum,
                          reasonValue: _reasonReturn,
                          onSelected: (type, value) {
                            setState(() {
                              _reasonReturn = value;
                              _reasonEnum = type;
                            });
                          },
                          onConfirm: () {
                            if (_pickupOrderImagesBloc.images.isEmpty) {
                              _deliveryBloc.error("empty_order_imgs_error");
                              return;
                            }
                            _deliveryBloc.confirmReturnOrder(
                              _reasonReturn,
                              _pickupOrderImagesBloc.images,
                              _reasonEnum == DeliveryReasonEnum.cancel
                                  ? OrderStatus.canceled
                                  : OrderStatus.delayed,
                            );
                          },
                          controller: controller,
                        )
                        : _ReportSuccess(
                          title: _getSuccessTitle(),
                          description: _getSuccessDescription(),
                        ),
              ),
            ),
          ),
          CameraPreviewPackage(
            onBack: () => controller.jumpToPage(0),
            onResult: (path) {
              controller.jumpToPage(0);
              var curPosition = LocationManager.currentLocation;
              _pickupOrderImagesBloc.addImg(
                path,
                trackingCode: _deliveryBloc.currentOrder!.trackingCode!,
                location: curPosition,
                shopAddress: _deliveryBloc.getDestinationAddr(),
                receiverName: _deliveryBloc.currentOrder?.customerName,
              );
            },
          ),
        ],
      ),
    );
  }

  void _handleListener(BuildContext context, DeliveryState state) {
    if (state is ReturnOrderState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          _onReportConfirm();
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
      }
    }
    if (state is DeliveryErrorState) {
      final name = ModalRoute.of(context)?.settings.name;
      if (name == PathRoutes.reportErrorOrder) {
        CustomDialog.showErrorDialog(context, message: state.message.tr());
      }
    }
  }
}

class _ReportSuccess extends StatelessWidget {
  final String title;
  final String description;

  const _ReportSuccess({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: const BoxDecoration(
            color: AppColors.green100,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: AppColors.green600, size: 20),
        ),
        AppSpacing.vertical(AppDimensions.smallSpacing),
        CustomText(text: title, bold: true),
        AppSpacing.vertical(AppDimensions.smallSpacing),
        CustomText(textAlign: TextAlign.center, text: description),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        CustomButton.primaryButton(
          onPressed: () {
            getIt<DeliveryBloc>().continueDelivery();
            Navigator.popUntil(
              context,
              (route) => route.settings.name == PathRoutes.masterPage,
            );
          },
          label: "continue".tr(),
        ),
      ],
    );
  }
}

class _ReportPending extends StatefulWidget {
  final Function()? onConfirm;
  final DeliveryReasonEnum? reasonType;
  final String reasonValue;
  final PageController? controller;
  final Function(DeliveryReasonEnum type, String value)? onSelected;

  const _ReportPending({
    this.onConfirm,
    this.controller,
    this.onSelected,
    this.reasonType,
    this.reasonValue = "",
  });

  @override
  State<_ReportPending> createState() => _ReportPendingState();
}

class _ReportPendingState extends State<_ReportPending> {
  FailReasons? _currentValue;
  DeliveryReasonEnum? _reasonType;
  final TextEditingController _reasonTypeController = TextEditingController();
  final TextEditingController _reasonValueController = TextEditingController();

  final DeliveryBloc _deliveryBloc = getIt();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    _reasonType = widget.reasonType;
    _currentValue = _deliveryBloc.failReasons.firstWhereOrNull(
      (rs) => rs.code == widget.reasonValue,
    );
    _reasonTypeController.text =
        DeliveryReasonEnumExt.mapName[_reasonType]?.tr() ?? "";
    _reasonValueController.text = _currentValue?.name ?? "";
    super.initState();
  }

  @override
  void dispose() {
    _reasonTypeController.dispose();
    _reasonValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var cancelReasons = _getCancelOrderReasons();

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(ImagePath.iconWarning, width: 40, height: 40),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomText(
              text: "photo_package".tr(),
              bold: true,
              size: TextSize.h4,
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            PickupOrderImagesSession(
              onTakePhotoTapped: () => widget.controller!.jumpToPage(1),
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomText(
              text: "cancel_or_postpone".tr(),
              bold: true,
              size: TextSize.h4,
            ),
            CustomDropdownMenu(
              enableSearch: false,
              validator: (value) {
                if (value == null) {
                  return "please_select_cancel_or_postpone".tr();
                }
                return null;
              },
              controller: _reasonTypeController,
              paddingMenu: AppDimensions.mediumSpacing * 4,
              initialValue: _reasonType,
              hintText: "please_select_cancel_or_postpone".tr(),
              onSelected: (value) {
                _reasonType = value;
                widget.onSelected?.call(
                  _reasonType!,
                  _currentValue?.code ?? "",
                );
              },
              menu:
                  DeliveryReasonEnumExt.mapName.entries
                      .map(
                        (rs) => DropdownMenuEntry(
                          value: rs.key,
                          label: rs.value.tr(),
                          labelWidget: CustomText(text: rs.value.tr()),
                        ),
                      )
                      .toList(),
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomText(text: "reason".tr(), bold: true, size: TextSize.h4),
            CustomDropdownMenu<FailReasons>(
              // requestFocusOnTap: false,
              validator: (value) {
                if (value == null) {
                  return "please_select_reason".tr();
                }
                return null;
              },
              controller: _reasonValueController,
              initialValue: _currentValue,
              paddingMenu: AppDimensions.mediumSpacing * 4,
              hintText: "please_select_reason".tr(),
              onSelected: (value) {
                _currentValue = value;
                widget.onSelected?.call(_reasonType!, _currentValue!.code!);
              },
              menu: _reasonType != null ? cancelReasons : [],
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomButton.primaryButton(
              label: "confirm".tr(),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  widget.onConfirm!();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  List<DropdownMenuEntry<FailReasons>> _getCancelOrderReasons() {
    return _deliveryBloc.failReasons
        .map(
          (rs) => DropdownMenuEntry<FailReasons>(
            value: rs,
            label: rs.name ?? "--",
            labelWidget: CustomText(text: rs.name),
          ),
        )
        .toList();
  }
}
