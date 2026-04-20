import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_state.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';

class DepositMarginQRView extends StatefulWidget {
  const DepositMarginQRView({super.key, this.onPrevious, this.onConfirm});

  final void Function()? onPrevious;
  final void Function()? onConfirm;

  @override
  State<DepositMarginQRView> createState() => _DepositMarginQRViewState();
}

class _DepositMarginQRViewState extends State<DepositMarginQRView> {
  bool isMoneyInputted = false;
  static const double _qrViewSize = 240;
  final DepositBloc _depositBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DepositBloc, DepositState>(
      bloc: _depositBloc,
      listener: _handleListener,
      builder: (context, state) {
        PaymentAccount? paymentAccount = _depositBloc.paymentMethod;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.mediumSpacing,
            vertical: AppDimensions.mediumSpacing,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomCard(
                width: double.maxFinite,
                padding: const EdgeInsets.all(AppDimensions.mediumSpacing),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "scan_qr_instruction".tr(),
                      textStyle: AppTextStyles.bodyLarge,
                    ),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: _qrViewSize,
                        height: _qrViewSize,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: CachedNetworkImageProvider(
                              _depositBloc.qrCodeUrl,
                            ),
                          ),
                          color: AppColors.neutral7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.maxFinite,
                padding: const EdgeInsets.all(AppDimensions.mediumSpacing),
                child: Column(
                  children: [
                    _buildInfoField(
                      title: "account_owner_name".tr(),
                      value:
                          paymentAccount?.accountName ??
                          paymentAccount?.cardHolderName,
                    ),
                    _buildInfoField(
                      title: "account_number".tr(),
                      value:
                          paymentAccount?.bankNumber ??
                          paymentAccount?.maskedCardNumber,
                    ),
                    _buildInfoField(
                      title: "account_bank".tr(),
                      value: paymentAccount?.bankName,
                    ),
                  ],
                ),
              ),
              AppSpacing.vertical(AppDimensions.largeSpacing),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: CustomButton.secondaryButton(
                      label: "previous".tr(),
                      onPressed: widget.onPrevious,
                    ),
                  ),
                  AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                  Expanded(
                    child: CustomButton.secondaryButton(
                      label: "transfered".tr(),
                      onPressed: widget.onConfirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    // return Padding(
    //   padding: const EdgeInsets.symmetric(
    //     horizontal: AppDimensions.mediumSpacing,
    //     vertical: AppDimensions.largeSpacing,
    //   ),
    //   child: AnimatedSwitcher(
    //     duration: Constant.fadeTransitionDur,
    //     child:
    //         !isMoneyInputted
    //             ? _ExpectedDepositView(
    //               onNextStep: () {
    //                 setState(() {
    //                   isMoneyInputted = true;
    //                 });
    //               },
    //             )
    //             : _PaymentQRInfoView(),
    //   ),
    // );
  }

  Widget _buildInfoField({required String title, required String? value}) =>
      Padding(
        padding: const EdgeInsets.all(AppDimensions.xxxSmallSpacing),
        child: Text.rich(
          TextSpan(
            text: "$title: ",
            style: AppTextStyles.bodyLarge.copyWith(color: AppColors.neutral6),
            children: [
              TextSpan(
                text: value,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.neutral3,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      );

  void _handleListener(BuildContext context, DepositState state) {
    if (state is DepositTransferInfoSubmittedState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showSuccessDialog(
            context,
            title: "info".tr(),
            message: "cod_transfer_mess".tr(),
            onClosed: () {
              PaymentBloc paymentBloc = getIt<PaymentBloc>();
              paymentBloc
                ..refreshCODWallet()
                ..fetchCodTransactionHistory();
              Navigator.pop(context);
            },
          );
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
      }
    }
  }
}

// class _ExpectedDepositView extends StatelessWidget {
//   const _ExpectedDepositView({super.key, this.onNextStep});

//   final void Function()? onNextStep;

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         CustomCard(
//           padding: EdgeInsets.all(AppDimensions.mediumSpacing),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               CustomTextField(
//                 lableText: "expected_deposit_money".tr(),
//                 prefix: Padding(
//                   padding: const EdgeInsets.only(
//                     right: AppDimensions.mediumSpacing,
//                   ),
//                   child: CustomText(
//                     text: Constant.currencyUnit,
//                     textStyle: AppTextStyles.bodyLarge,
//                     color: AppColors.neutral5,
//                   ),
//                 ),
//                 suffixIcon: IconButton(
//                   onPressed: () {},
//                   icon: Icon(CupertinoIcons.question_circle),
//                 ),
//                 keyboardType: TextInputType.number,
//               ),
//               AppSpacing.vertical(AppDimensions.xSmallSpacing),
//               CustomText(
//                 text:
//                     "${"min_deposit_money".tr()} ${StringUtils.formatCurrency(Constant.minTopUpAmount, withUnit: true)}",
//                 textStyle: AppTextStyles.labelMedium,
//                 color: AppColors.neutral5,
//               ),
//             ],
//           ),
//         ),
//         AppSpacing.vertical(AppDimensions.largeSpacing),
//         CustomButton.primaryButton(
//           label: "execute".tr(),
//           // onPressed: () {
//           //   onNextStep?.call();
//           // },
//         ),
//       ],
//     );
//   }
// }

// class _PaymentQRInfoView extends StatelessWidget {
//   const _PaymentQRInfoView({super.key});

//   static const double _qrViewSize = 240;

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       physics: const BouncingScrollPhysics(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           CustomCard(
//             width: double.maxFinite,
//             padding: EdgeInsets.all(AppDimensions.mediumSpacing),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 CustomText(
//                   text: "scan_qr_instruction".tr(),
//                   textStyle: AppTextStyles.bodyLarge,
//                 ),
//                 AppSpacing.vertical(AppDimensions.mediumSpacing),
//                 Align(
//                   alignment: Alignment.center,
//                   child: Container(
//                     width: _qrViewSize,
//                     height: _qrViewSize,
//                     color: AppColors.neutral7,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           AppSpacing.vertical(AppDimensions.largeSpacing),
//           CustomText(
//             text: "beneficiary_bank".tr(),
//             textStyle: AppTextStyles.titleLarge,
//           ),
//           AppSpacing.vertical(AppDimensions.mediumSpacing),
//           BeneficiaryBankCard(),
//           AppSpacing.vertical(AppDimensions.mediumSpacing),
//           CustomTextField(
//             lableText: "bank_acc_number".tr(),
//             suffixIcon: const CustomTextFieldCopyButton(),
//           ),
//           AppSpacing.vertical(AppDimensions.smallSpacing),
//           CustomTextField(lableText: "bank_acc_owner_name".tr()),
//           AppSpacing.vertical(AppDimensions.smallSpacing),
//           CustomTextField(
//             lableText: "money_to_transfer".tr(),
//             suffixIcon: const CustomTextFieldCopyButton(),
//           ),
//           AppSpacing.vertical(AppDimensions.smallSpacing),
//           CustomTextField(
//             lableText: "content".tr(),
//             suffixIcon: const CustomTextFieldCopyButton(),
//           ),
//         ],
//       ),
//     );
//   }
// }
