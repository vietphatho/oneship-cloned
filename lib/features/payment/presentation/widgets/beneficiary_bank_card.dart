import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/presentation/views/payment_method_page.dart';

class BeneficiaryBankCard extends StatelessWidget {
  const BeneficiaryBankCard({
    super.key,
    this.paymentAccount,
    this.onPaymentSelected,
    required this.type,
  });

  final PaymentAccount? paymentAccount;
  final BankAccountType type;
  final void Function(PaymentAccount paymentAccount)? onPaymentSelected;

  @override
  Widget build(BuildContext context) {
    if (paymentAccount == null) {
      return _SelectAccountButton(
        onPaymentSelected: onPaymentSelected,
        type: type,
      );
    }

    return CustomAnimatedPressableWidget(
      onTap: () => _onChangedMethod.call(context),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.neutral9,
          borderRadius: AppDimensions.largeBorderRadius,
        ),
        padding: AppDimensions.mediumPaddingAll,
        child: Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.neutral8,
              ),
              padding: const EdgeInsets.all(AppDimensions.smallSpacing),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Image.network(
                  paymentAccount!.logoUrl ?? "",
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
                    text:
                        paymentAccount!.bankShortName ??
                        paymentAccount!.bankName,
                    textStyle: AppTextStyles.titleLarge,
                  ),
                  AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                  CustomText(
                    text:
                        paymentAccount!.bankNumber ??
                        paymentAccount!.maskedCardNumber,
                    textStyle: AppTextStyles.bodyMedium,
                    color: AppColors.neutral4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onChangedMethod(BuildContext context) {
    Navigator.pushNamed(
      context,
      PathRoutes.paymentMethodPage,
      arguments: {
        PaymentMethodPage.isPaymentMethodSelectedFlow: true,
        PaymentMethodPage.bankAccountsType: type,
      },
    ).then((selectedPayment) {
      if (selectedPayment is PaymentAccount) {
        onPaymentSelected?.call(selectedPayment);
      }
    });
  }
}

class _SelectAccountButton extends StatelessWidget {
  const _SelectAccountButton({this.onPaymentSelected, required this.type});

  final void Function(PaymentAccount paymentAccount)? onPaymentSelected;
  final BankAccountType type;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return InkWell(
      onTap: () {
        FunctionUtils.delayOnTap(() {
          Navigator.pushNamed(
            context,
            PathRoutes.paymentMethodPage,
            arguments: {
              PaymentMethodPage.isPaymentMethodSelectedFlow: true,
              PaymentMethodPage.bankAccountsType: type,
            },
          ).then((selectedPayment) {
            if (selectedPayment is PaymentAccount) {
              onPaymentSelected?.call(selectedPayment);
            }
          });
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.appColor.withAlpha(40),
          borderRadius: AppDimensions.largeBorderRadius,
        ),
        padding: const EdgeInsets.all(AppDimensions.mediumSpacing),
        width: double.maxFinite,
        child: Row(
          children: [
            const Icon(Icons.add_card_rounded, color: AppColors.appColor),
            AppSpacing.horizontal(AppDimensions.smallSpacing),
            CustomText(
              text: "select_destination_account".tr(),
              textStyle: AppTextStyles.bodyMedium,
              color: colorScheme.onSurface,
            ),
          ],
        ),
      ),
    );
  }
}
