import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/extensions/currency_input_formatter.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_event.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_state.dart';
import 'package:oneship_mobile/features/payment/presentation/views/request_second_password_dialog.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/beneficiary_bank_card.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/withdraw_history_card.dart';

class WithdrawPage extends StatefulWidget {
  const WithdrawPage({super.key});

  @override
  State<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends State<WithdrawPage> {
  final WithdrawBloc _withdrawBloc = getIt.get();
  final PaymentBloc _paymentBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _withdrawBloc.paymentMethod = _paymentBloc.defaultPaymentMethod;
  }

  @override
  void dispose() {
    getIt.resetLazySingleton<WithdrawBloc>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WithdrawBloc, WithdrawState>(
      bloc: _withdrawBloc,
      listener: _handleListener,
      child: ScreenMain(
        appBarTitle: "withdraw".tr(),
        padding: AppDimensions.mediumPaddingHorizontal,
        resizeToAvoidBottomInset: true,
        child: Column(
          children: [
            Expanded(child: _WithdrawView()),
            const Divider(),
            AppSpacing.vertical(AppDimensions.smallSpacing),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "total_withdrawal_money".tr(),
                        textStyle: AppTextStyles.bodyLarge,
                        color: AppColors.neutral3,
                        bold: true,
                      ),
                      AppSpacing.vertical(AppDimensions.smallSpacing),
                      BlocBuilder<WithdrawBloc, WithdrawState>(
                        bloc: _withdrawBloc,
                        buildWhen:
                            (_, state) =>
                                state is WithdrawDataChangedState &&
                                state.event ==
                                    WithdrawDataChangeEvent.expWithdrawChanged,
                        builder: (context, state) {
                          return CustomText(
                            text: _withdrawBloc.expWithdrawAmountInText,
                            textStyle: AppTextStyles.titleLarge,
                            color: AppColors.appColor,
                            bold: true,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(child: _WithdrawButton()),
              ],
            ),
            AppSpacing.vertical(AppDimensions.largeSpacing),
          ],
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, WithdrawState state) {
    if (state is WithdrawSubmitedState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          String balance = StringUtils.formatCurrency(
            state.resource.data?.balanceAfter ?? 0,
            withUnit: true,
          );
          CustomDialog.showSuccessDialog(
            context,
            message: "${"balance_after".tr()}: $balance",
            onClosed: () {
              _paymentBloc.refreshWallet();
              Navigator.pop(context);
            },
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

class _WithdrawView extends StatelessWidget {
  const _WithdrawView();

  @override
  Widget build(BuildContext context) {
    final WithdrawBloc withdrawBloc = getIt.get();
    final String minWithdrawAmount = StringUtils.formatCurrency(
      Constant.minTopUpAmount,
      withUnit: true,
    );

    return SingleChildScrollView(
      padding: AppDimensions.largePaddingVertical,
      child: Column(
        children: [
          CustomCard(
            padding: AppDimensions.mediumPaddingAll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  lableText: "expected_withdraw_money".tr(),
                  helper: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.xxSmallSpacing,
                    ),
                    child: CustomText(
                      text: "${"min_withdraw_money".tr()} $minWithdrawAmount",
                      textStyle: AppTextStyles.labelMedium,
                      color: AppColors.neutral5,
                    ),
                  ),
                  prefix: const Padding(
                    padding: EdgeInsets.only(
                      right: AppDimensions.mediumSpacing,
                    ),
                    child: CustomText(
                      text: Constant.currencyUnit,
                      textStyle: AppTextStyles.bodyLarge,
                      color: AppColors.neutral5,
                    ),
                  ),
                  // suffixIcon: IconButton(
                  //   onPressed: () {},
                  //   icon: Icon(CupertinoIcons.question_circle),
                  // ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [CurrencyInputFormatter()],
                  validator: Validators.validateWithdrawAmount,
                  validateMode: AutovalidateMode.onUserInteraction,
                  onChanged: (value) {
                    int? amount = int.tryParse(value.replaceAll(".", ""));
                    withdrawBloc.expWithdrawAmount = amount ?? 0;
                  },
                ),
                // AppSpacing.vertical(AppDimensions.xSmallSpacing),
                // CustomText(
                //   text: "${"min_withdraw_money".tr()} $minWithdrawAmount",
                //   textStyle: AppTextStyles.labelMedium,
                //   color: AppColors.neutral5,
                // ),
              ],
            ),
          ),
          AppSpacing.vertical(AppDimensions.mediumSpacing),
          CustomCard(
            padding: AppDimensions.xxSmallPaddingAll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.mediumSpacing,
                    horizontal: AppDimensions.mediumSpacing,
                  ),
                  child: CustomText(
                    text: "receive_money_method".tr(),
                    textStyle: AppTextStyles.titleMedium,
                  ),
                ),
                BlocBuilder(
                  bloc: withdrawBloc,
                  buildWhen:
                      (previous, current) =>
                          current is WithdrawDataChangedState &&
                          current.event ==
                              WithdrawDataChangeEvent.paymentAccountChanged,
                  builder: (context, state) {
                    return BeneficiaryBankCard(
                      paymentAccount: withdrawBloc.paymentMethod,
                      type: BankAccountType.personal,
                      onPaymentSelected: (paymentAccount) {
                        withdrawBloc.paymentMethod = paymentAccount;
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          AppSpacing.vertical(AppDimensions.mediumSpacing),
          const WithdrawHistoryCard(),
        ],
      ),
    );
  }
}

class _WithdrawButton extends StatelessWidget {
  const _WithdrawButton();

  @override
  Widget build(BuildContext context) {
    final WithdrawBloc withdrawBloc = getIt.get();

    return BlocBuilder(
      bloc: withdrawBloc,
      buildWhen: (_, state) => state is WithdrawDataChangedState,
      builder: (context, state) {
        return CustomButton.primaryButton(
          label: "withdraw".tr(),
          onPressed:
              withdrawBloc.expWithdrawAmount >= Constant.minTopUpAmount &&
                      withdrawBloc.paymentMethod?.id != null
                  ? () => _onWithdrawPressed(context)
                  : null,
        );
      },
    );
  }

  void _onWithdrawPressed(BuildContext context) async {
    final WithdrawBloc withdrawBloc = getIt.get();
    String? secondPw = await RequestSecondPasswordDialog.show(context);
    if (secondPw != null) {
      withdrawBloc.withdraw(secondPw);
    }
  }
}
