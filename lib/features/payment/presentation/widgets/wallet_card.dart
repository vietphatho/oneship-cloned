import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_state.dart';

class WalletCard extends StatelessWidget {
  const WalletCard({super.key});

  @override
  Widget build(BuildContext context) {
    final double iconSize = 24.0;
    final PaymentBloc paymentBloc = getIt.get();

    return CustomCard(
      padding: AppDimensions.xxSmallPaddingAll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.smallSpacing),
            child: CustomText(
              text: "wallet".tr(),
              textStyle: AppTextStyles.titleLarge,
              color: AppTheme.getColorScheme(context).onSurface,
            ),
          ),
          BlocBuilder<PaymentBloc, PaymentState>(
            bloc: paymentBloc,
            buildWhen:
                (previous, current) =>
                    current is PaymentPrimaryAccountFetchedState ||
                    current is PaymentDepositAmountFetchedState,
            builder: (context, state) {
              return Container(
                decoration: BoxDecoration(
                  color: AppTheme.getColorScheme(context).surfaceContainerHigh,
                  borderRadius: AppDimensions.mediumBorderRadius,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.largeSpacing,
                  vertical: AppDimensions.largeSpacing,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          "assets/icons/ic_money_1.svg",
                          width: iconSize,
                        ),
                        AppSpacing.horizontal(AppDimensions.smallSpacing),
                        CustomText(
                          text: "primary_balance".tr(),
                          textStyle: AppTextStyles.bodyLarge,
                          color: AppTheme.getColorScheme(context).onSurface,
                        ),
                        const Spacer(),
                        CustomText(
                          text:
                              paymentBloc.primaryBalance ??
                              "0 ${Constant.currencyUnit}",
                          bold: true,
                          textStyle: AppTextStyles.titleMedium,
                          color:
                              AppTheme.getColorScheme(context).onSurfaceVariant,
                        ),
                      ],
                    ),
                    AppSpacing.vertical(AppDimensions.smallSpacing),
                    Row(
                      children: [
                        SvgPicture.asset(
                          "assets/icons/ic_money_2.svg",
                          width: iconSize,
                        ),
                        AppSpacing.horizontal(AppDimensions.smallSpacing),
                        CustomText(
                          text: "deposit".tr(),
                          textStyle: AppTextStyles.bodyLarge,
                          color: AppTheme.getColorScheme(context).onSurface,
                        ),
                        const Spacer(),
                        CustomText(
                          text:
                              paymentBloc.depositBalance ??
                              "0 ${Constant.currencyUnit}",
                          bold: true,
                          textStyle: AppTextStyles.titleMedium,
                          color:
                              AppTheme.getColorScheme(context).onSurfaceVariant,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const Row(children: [_WithdrawOption(), _DepositOption()]),
        ],
      ),
    );
  }
}

class _WithdrawOption extends StatelessWidget {
  const _WithdrawOption();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        Future.delayed(Constant.defaultDelayOnTap).then((_) {
          if (!context.mounted) return;
          Navigator.pushNamed(context, PathRoutes.withdrawPage);
        });
      },
      icon: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.mediumSpacing,
          horizontal: AppDimensions.smallSpacing,
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              "assets/icons/ic_withdrawal.svg",
              width: AppDimensions.mediumIconSize,
            ),
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
            CustomText(
              text: "withdrawal".tr(),
              textStyle: AppTextStyles.bodyLarge,
              color: AppTheme.getColorScheme(context).onSurface,
            ),
          ],
        ),
      ),
    );
  }
}

class _DepositOption extends StatelessWidget {
  const _DepositOption();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        Future.delayed(Constant.defaultDelayOnTap).then((_) {
          if (!context.mounted) return;
          Navigator.pushNamed(context, PathRoutes.depositMarginPage);
        });
      },
      icon: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.mediumSpacing,
          horizontal: AppDimensions.smallSpacing,
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              "assets/icons/ic_deposit.svg",
              width: AppDimensions.mediumIconSize,
            ),
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
            CustomText(
              text: "deposit".tr(),
              textStyle: AppTextStyles.bodyLarge,
              color: AppTheme.getColorScheme(context).onSurface,
            ),
          ],
        ),
      ),
    );
  }
}
