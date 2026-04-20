import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_state.dart';
import 'package:oneship_mobile/features/payment/presentation/views/payment_account_detail_dialog.dart';
import 'package:oneship_mobile/features/payment/presentation/views/scan_bank_card_bottom_sheet.dart';

class PaymentMethodPage extends StatefulWidget {
  const PaymentMethodPage({super.key});

  @override
  State<PaymentMethodPage> createState() => _PaymentMethodPageState();

  static const String isPaymentMethodSelectedFlow =
      "is_payment_method_selected_flow";
  static const String bankAccountsType = "bank_accounts_type";
}

class _PaymentMethodPageState extends State<PaymentMethodPage> {
  final PaymentBloc _paymentBloc = getIt.get<PaymentBloc>();
  late bool isPaymentMethodSelectedFlow;
  BankAccountType? bankAccountType;

  @override
  void initState() {
    super.initState();

    Future.delayed(Durations.short1).then((_) {
      if (!mounted) return;
      Map? args = ModalRoute.of(context)!.settings.arguments as Map?;
      isPaymentMethodSelectedFlow =
          args?[PaymentMethodPage.isPaymentMethodSelectedFlow] ?? false;

      setState(() {
        bankAccountType =
            args?[PaymentMethodPage.bankAccountsType] ??
            BankAccountType.personal;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return ScreenMain(
      appBarTitle: "payment_method".tr(),
      // padding: EdgeInsets.symmetric(horizontal: AppDimensions.mediumSpacing),
      child: BlocConsumer<PaymentBloc, PaymentState>(
        bloc: _paymentBloc,
        listener: _handleListener,
        buildWhen: (_, state) => state is PaymentLinkedAccountFetchedState,
        builder: (context, state) {
          if (bankAccountType == BankAccountType.company) {
            return ListView.separated(
              itemBuilder:
                  (context, index) => _PaymentInfoItem(
                    paymentAcc: _paymentBloc.companyBankAccounts[index],
                    onTap: _onSelected,
                  ),
              separatorBuilder:
                  (_, index) => AppSpacing.vertical(AppDimensions.smallSpacing),
              itemCount: _paymentBloc.companyBankAccounts.length,
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSpacing.vertical(AppDimensions.largeSpacing),
                if (_paymentBloc.defaultPaymentMethod != null) ...[
                  Padding(
                    padding: AppDimensions.mediumPaddingAll,
                    child: CustomText(
                      text: "default_payment_method".tr(),
                      textStyle: AppTextStyles.titleLarge,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  _PaymentInfoItem(
                    paymentAcc: _paymentBloc.defaultPaymentMethod!,
                    onTap: _onSelected,
                  ),
                ],
                Padding(
                  padding: AppDimensions.mediumPaddingAll,
                  child: CustomText(
                    text: "linked_payment_method".tr(),
                    textStyle: AppTextStyles.titleLarge,
                    color: colorScheme.onSurface,
                  ),
                ),
                Column(
                  children:
                      _paymentBloc.linkedPaymentAccount.map((account) {
                        if (account.isDefault == true) return const SizedBox();
                        return _PaymentInfoItem(
                          paymentAcc: account,
                          onTap: _onSelected,
                        );
                      }).toList(),
                ),
                Padding(
                  padding: AppDimensions.mediumPaddingAll,
                  child: CustomText(
                    text: "add_new_payment_method".tr(),
                    textStyle: AppTextStyles.titleLarge,
                    color: colorScheme.onSurface,
                  ),
                ),
                const _AddPaymentMethodButton(),
                AppSpacing.vertical(AppDimensions.largeSpacing),
              ],
            ),
          );
        },
      ),
    );
  }

  void _onSelected(PaymentAccount paymentAcc) {
    if (isPaymentMethodSelectedFlow) {
      Navigator.pop(context, paymentAcc);
    } else {
      PaymentAccountDetailDialog.show(
        context,
        paymentAcc: paymentAcc,
        isDefault: paymentAcc.isDefault,
        onSetDefault: () {
          _paymentBloc.setDefaultPayment(paymentAcc.id!);
        },
      );
    }
  }

  void _handleListener(BuildContext context, PaymentState state) {
    if (state is PaymentSetDefaultPaymentMethodState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          _paymentBloc.fetchLinkedAccounts();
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

class _AddPaymentMethodButton extends StatelessWidget {
  const _AddPaymentMethodButton();

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return InkWell(
      onTap: () {
        FunctionUtils.delayOnTap(() {
          Navigator.pushNamed(context, PathRoutes.addPaymentAccountPage);
          ScanBankCardBottomSheet.show(context);
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.mediumSpacing,
          vertical: AppDimensions.xSmallSpacing,
        ),
        child: Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neutral9,
              ),
              padding: const EdgeInsets.all(AppDimensions.smallSpacing),
              child: SvgPicture.asset(
                ImagePath.iconMoney,
                width: AppDimensions.smallIconSize * 2,
              ),
            ),
            AppSpacing.horizontal(AppDimensions.mediumSpacing),
            CustomText(
              text: "bank_account".tr(),
              textStyle: AppTextStyles.bodyLarge,
              color: colorScheme.onSurface,
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: AppDimensions.xSmallIconSize,
              color: AppColors.neutral6,
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentInfoItem extends StatelessWidget {
  const _PaymentInfoItem({required this.paymentAcc, this.onTap});

  final PaymentAccount paymentAcc;
  final void Function(PaymentAccount paymentAcc)? onTap;

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);

    return InkWell(
      onTap: () {
        FunctionUtils.delayOnTap(() {
          onTap?.call(paymentAcc);
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.mediumSpacing,
          vertical: AppDimensions.xSmallSpacing,
        ),
        child: Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neutral9,
              ),
              padding: const EdgeInsets.all(AppDimensions.smallSpacing),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Image.network(
                  paymentAcc.logoUrl ?? "",
                  errorBuilder:
                      (context, error, stackTrace) => const Icon(
                        Icons.account_balance_rounded,
                        color: AppColors.neutral7,
                      ),
                ),
              ),
            ),
            AppSpacing.horizontal(AppDimensions.mediumSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: paymentAcc.bankShortName ?? paymentAcc.bankName,
                    textStyle: AppTextStyles.labelLarge,
                    color: isDarkMode ? AppColors.neutral8 : AppColors.neutral4,
                  ),
                  AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                  CustomText(
                    text: paymentAcc.bankNumber ?? paymentAcc.maskedCardNumber,
                    textStyle: AppTextStyles.bodyMedium,
                    color: AppColors.neutral5,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: AppDimensions.xSmallIconSize,
              color: AppColors.neutral6,
            ),
          ],
        ),
      ),
    );
  }
}
