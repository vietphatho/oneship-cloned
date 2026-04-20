// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:oneship_mobile/core/base/base_import_components.dart';
// import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
// import 'package:oneship_mobile/core/base/components/custom_qr_scanning_button.dart';
// import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
// import 'package:oneship_mobile/core/base/components/screen_main.dart';
// import 'package:oneship_mobile/core/constants/result.dart';
// import 'package:oneship_mobile/core/routes/path_routes.dart';
// import 'package:oneship_mobile/core/routes/route_observer_page.dart';
// import 'package:oneship_mobile/core/size/text_size.dart';
// import 'package:oneship_mobile/core/utils/validators.dart';
// import 'package:oneship_mobile/di/injection_container.dart';
// import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
// import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';

// class ConfirmShipment extends StatefulWidget {
//   const ConfirmShipment({super.key});

//   @override
//   State<ConfirmShipment> createState() => _ConfirmShipmentState();
// }

// class _ConfirmShipmentState extends State<ConfirmShipment> {
//   TextEditingController idController = TextEditingController();
//   final DeliveryBloc _deliveryBloc = getIt.get();

//   final GlobalKey<FormState> _formKey = GlobalKey();

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<DeliveryBloc, DeliveryState>(
//       bloc: _deliveryBloc,
//       listener: _handleListener,
//       listenWhen:
//           (previous, current) =>
//               current is DeliveryGetOrderPackagesListState ||
//               current is DeliveryErrorState,
//       child: ScreenMain(
//         padding: AppDimensions.mediumPaddingAll,
//         appBarTitle: "confirm_shipment".tr(),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               Container(
//                 padding: AppDimensions.smallPaddingAll,
//                 decoration: BoxDecoration(
//                   borderRadius: AppDimensions.smallBorderRadius,
//                   border: Border.all(color: AppColors.grey200),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     CustomText(
//                       text: "id_package".tr(),
//                       bold: true,
//                       size: TextSize.h4,
//                     ),
//                     AppSpacing.vertical(AppDimensions.xxSmallSpacing),
//                     CustomText(
//                       text: "id_package_instruction".tr(),
//                       textStyle: AppTextStyles.bodyMedium,
//                       color: AppColors.neutral6,
//                     ),
//                     AppSpacing.vertical(AppDimensions.xSmallSpacing),
//                     CustomTextField(
//                       textEditingController: idController,
//                       hintText: "VD: 783ABCD1",
//                       validator: Validators.validateRequiredText,
//                       onFieldSubmitted: (value) => _onConfirmTapped(),
//                       // textCapitalization: TextCapitalization.characters,
//                       suffixIcon: CustomQrScanningButton(
//                         onQrScanned: (scannedQr) {
//                           idController.text = scannedQr;
//                           _onConfirmTapped();
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               AppSpacing.vertical(AppDimensions.mediumSpacing),
//               CustomButton.primaryButton(
//                 onPressed: _onConfirmTapped,
//                 label: "continue".tr(),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _onConfirmTapped() {
//     // if (_formKey.currentState?.validate() ?? false) {
//     //   _deliveryBloc.fetchOrderPackages(idController.text.trim());
//     // }
//   }

//   void _handleListener(BuildContext context, DeliveryState state) {
//     if (state is DeliveryGetOrderPackagesListState) {
//       switch (state.resource.state) {
//         case Result.loading:
//           CustomDialog.showLoadingDialog(context);
//           break;
//         case Result.success:
//           CustomDialog.hideLoadingDialog(context);
//           Navigator.pushNamed(context, PathRoutes.singlePackageCheckingPage);
//           break;
//         case Result.error:
//           CustomDialog.hideLoadingDialog(context);
//           CustomDialog.showErrorDialog(
//             context,
//             message: state.resource.message,
//           );
//           break;
//       }
//     } else if (state is DeliveryErrorState) {
//       final name = RouteObserverPage.currentRoute;
//       if (name == PathRoutes.confirmShipment) {
//         CustomDialog.showErrorDialog(context, message: state.message);
//       }
//     }
//   }
// }
