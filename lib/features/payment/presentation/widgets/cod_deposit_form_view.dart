import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_event.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_state.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/account_number_text_field.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/account_owner_name_text_field.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/beneficiary_bank_card.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/cod_amount_to_transfer_text_field.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/cod_deposit_transfer_content_text_field.dart';

class CodDepositFormView extends StatelessWidget {
  const CodDepositFormView({super.key, this.onNext});

  final void Function()? onNext;

  @override
  Widget build(BuildContext context) {
    final DepositBloc depositBloc = getIt.get();
    final PaymentBloc paymentBloc = getIt.get();
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocListener(
      bloc: depositBloc,
      listenWhen:
          (_, state) =>
              state is DepositQrGeneratedState || state is DepositErrorState,
      listener: _handleListener,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.mediumSpacing,
          vertical: AppDimensions.largeSpacing,
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "beneficiary_bank".tr(),
                      textStyle: AppTextStyles.titleLarge,
                      color: colorScheme.onSurface,
                    ),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    BlocBuilder(
                      bloc: depositBloc,
                      buildWhen:
                          (previous, current) =>
                              current is DepositDataChangedState &&
                              current.event ==
                                  DepositDataChangeEvent.paymentAccountChanged,
                      builder: (context, state) {
                        return BeneficiaryBankCard(
                          paymentAccount: depositBloc.paymentMethod,
                          type: BankAccountType.company,
                          onPaymentSelected: (paymentAccount) {
                            depositBloc.paymentMethod = paymentAccount;
                          },
                        );
                      },
                    ),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    const AccountNumberTextField(),
                    AppSpacing.vertical(AppDimensions.smallSpacing),
                    const AccountOwnerNameTextField(),
                    AppSpacing.vertical(AppDimensions.smallSpacing),
                    const CodAmountToTransferTextField(),
                    AppSpacing.vertical(AppDimensions.smallSpacing),
                    const CodDepositTransferContentTextField(),
                    AppSpacing.vertical(AppDimensions.smallSpacing),
                  ],
                ),
              ),
            ),
            _GenerateQrButton(
              onPressed: () {
                if (depositBloc.depositAmount >
                    (paymentBloc.codAccount?.balance ?? 0)) {
                  depositBloc.error("warning_deposit_amount".tr());
                  return;
                }
                depositBloc.generateQr(
                  amount: depositBloc.depositAmount,
                  note: depositBloc.transferNote,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, DepositState state) {
    if (state is DepositQrGeneratedState) {
      onNext?.call();
    } else if (state is DepositErrorState) {
      CustomDialog.showErrorDialog(context, message: state.message);
    }
  }
}

class _GenerateQrButton extends StatelessWidget {
  const _GenerateQrButton({this.onPressed});

  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    final DepositBloc depositBloc = getIt.get();

    return BlocBuilder<DepositBloc, DepositState>(
      bloc: depositBloc,
      builder: (context, state) {
        return CustomButton.primaryButton(
          label: "generate_qr_code".tr(),
          onPressed: depositBloc.canGenerateQr ? onPressed : null,
        );
      },
    );
  }
}
