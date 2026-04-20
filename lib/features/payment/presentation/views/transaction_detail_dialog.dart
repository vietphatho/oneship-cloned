import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/data/models/response/transaction_detail_response.dart';

class TransactionDetailDialog {
  static bool _isShowing = false;

  static void show(BuildContext context, TransactionDetailResponse? data) {
    if (_isShowing) return;

    _isShowing = true;
    CustomDialog.showCustomDialog(
      context,
      child: _TransactionDetailDialogView(data: data),
      actionButtons: CustomButton.secondaryButton(
        label: "close".tr(),
        onPressed: () => Navigator.pop(context),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.smallSpacing,
        vertical: AppDimensions.xLargeSpacing,
      ),
    ).whenComplete(() {
      _isShowing = false;
    });
  }
}

class _TransactionDetailDialogView extends StatelessWidget {
  const _TransactionDetailDialogView({required this.data});

  final TransactionDetailResponse? data;

  static final _dateFormat = DateFormat(Constant.defaultDateTimeFormat);

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.white.valueOpacity(0.6),
                blurRadius: 20,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.white.valueOpacity(0.2),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
          child: SvgPicture.asset(
            "assets/icons/ic_money_2.svg",
            width: AppDimensions.largeIconSize * 2,
          ),
        ),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        CustomText(
          text: "transaction_detail".tr(),
          textStyle: AppTextStyles.titleLarge,
          color: AppTheme.getColorScheme(context).onSurface,
          shadows:
              isDarkMode
                  ? null
                  : const [
                    Shadow(color: AppColors.neutral9, blurRadius: 24),
                    Shadow(color: Colors.white, blurRadius: 40),
                  ],
        ),
        AppSpacing.vertical(AppDimensions.largeSpacing),
        _InfoField(title: "transaction_id".tr(), value: data?.id),
        // _InfoField(
        //   title: "money_source".tr(),
        //   value: data?.transactionType.typeName.tr(),
        // ),
        _InfoField(title: "detail".tr(), value: data?.transactionBrief),
        _InfoField(
          title: "transaction_type".tr(),
          value: data?.enumTransactionSource.sourceName.tr(),
        ),
        _InfoField(
          title: "amount".tr(),
          value:
              data?.amount != null
                  ? StringUtils.formatCurrency(data!.amount!, withUnit: true)
                  : null,
        ),
        _InfoField(
          title: "transaction_date".tr(),
          value:
              data?.createdAt != null
                  ? _dateFormat.format(data!.createdAt!.toLocal())
                  : null,
        ),
        if (data?.paymentCard != null) ...[
          _InfoField(
            title: "bank_name".tr(),
            value: data?.paymentCard?.bankName,
          ),
          _InfoField(
            title: "bank_acc_owner_name".tr(),
            value: data?.paymentCard?.cardHolderName,
          ),
          _InfoField(
            title: "bank_acc_number".tr(),
            value: data?.paymentCard?.maskedCardNumber,
          ),
        ],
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
    bool isDarkMode = AppTheme.isDarkMode(context);
    var colorScheme = AppTheme.getColorScheme(context);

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
            color: isDarkMode ? AppColors.neutral7 : AppColors.neutral4,
            shadows:
                isDarkMode
                    ? null
                    : const [
                      Shadow(color: AppColors.neutral9, blurRadius: 24),
                      Shadow(color: Colors.white, blurRadius: 40),
                    ],
          ),
          AppSpacing.horizontal(AppDimensions.smallSpacing),
          Expanded(
            child:
                customValue ??
                CustomText(
                  text: value ?? "--",
                  textAlign: TextAlign.end,
                  textStyle: AppTextStyles.bodyLarge,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                  shadows:
                      isDarkMode
                          ? null
                          : const [
                            Shadow(color: AppColors.neutral9, blurRadius: 24),
                            Shadow(color: Colors.white, blurRadius: 40),
                          ],
                ),
          ),
        ],
      ),
    );
  }
}
