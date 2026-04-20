import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';

class PaymentAccountDetailDialog {
  static Future<void> show(
    BuildContext context, {
    required PaymentAccount paymentAcc,
    bool? isDefault,
    void Function()? onSetDefault,
  }) {
    var colorScheme = AppTheme.getColorScheme(context);

    return CustomDialog.showCustomDialog(
      context,
      header: Icon(
        CupertinoIcons.info_circle_fill,
        color: colorScheme.onSurface,
        size: AppDimensions.largeIconSize * 2,
      ),
      child: _PaymentAccountDetailDialogView(data: paymentAcc),
      actionButtons: Column(
        children: [
          if (isDefault != true)
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                onSetDefault?.call();
              },
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.smallSpacing),
                child: CustomText(
                  text: "set_default_payment_acc_question".tr(),
                  color: AppColors.appColor,
                  textStyle: AppTextStyles.titleMedium,
                  textAlign: TextAlign.center,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          CustomButton.secondaryButton(
            label: "close".tr(),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppDimensions.smallSpacing),
    );
  }
}

class _PaymentAccountDetailDialogView extends StatelessWidget {
  const _PaymentAccountDetailDialogView({required this.data});

  final PaymentAccount data;

  @override
  Widget build(BuildContext context) {
    var isDarkMode = AppTheme.isDarkMode(context);
    var colorScheme = AppTheme.getColorScheme(context);

    return Column(
      children: [
        CustomText(
          text: "info".tr(),
          textStyle: AppTextStyles.titleLarge,
          color: colorScheme.onSurface,
          shadows:
              isDarkMode
                  ? null
                  : const [
                    Shadow(color: AppColors.neutral9, blurRadius: 24),
                    Shadow(color: Colors.white, blurRadius: 40),
                  ],
        ),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        _InfoField(title: "bank_name".tr(), value: data.bankName),
        _InfoField(title: "bank_acc_number".tr(), value: data.maskedCardNumber),
        _InfoField(
          title: "bank_acc_owner_name".tr(),
          value: data.cardHolderName,
        ),
      ],
    );
  }
}

class _InfoField extends StatelessWidget {
  const _InfoField({required this.title, this.value, this.customValue});

  final String title;
  final String? value;
  final Widget? customValue;

  @override
  Widget build(BuildContext context) {
    var isDarkMode = AppTheme.isDarkMode(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.xxSmallSpacing,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: title,
            textStyle: AppTextStyles.bodyMedium,
            color: isDarkMode ? AppColors.neutral9 : AppColors.neutral4,
            shadows:
                isDarkMode
                    ? null
                    : const [
                      Shadow(color: Colors.white, blurRadius: 24),
                      Shadow(color: Colors.white, blurRadius: 40),
                    ],
          ),
          Expanded(
            child:
                customValue ??
                CustomText(
                  text: value ?? "--",
                  textAlign: TextAlign.end,
                  textStyle: AppTextStyles.titleMedium,
                  color: AppTheme.getColorScheme(context).onSurface,
                  shadows:
                      isDarkMode
                          ? null
                          : const [
                            Shadow(color: Colors.white, blurRadius: 24),
                            Shadow(color: Colors.white, blurRadius: 40),
                          ],
                ),
          ),
        ],
      ),
    );
  }
}
