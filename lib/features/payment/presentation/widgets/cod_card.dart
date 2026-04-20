import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_state.dart';

import '../bloc/deposit_bloc.dart';

class CodCard extends StatelessWidget {
  const CodCard({super.key});

  @override
  Widget build(BuildContext context) {
    final PaymentBloc paymentBloc = getIt.get();

    return BlocBuilder(
      bloc: paymentBloc,
      buildWhen: (_, state) => state is PaymentCODAmountFetchedState,
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            Navigator.pushNamed(context, PathRoutes.codHistoryPage);
          },
          child: CustomCard(
            padding: AppDimensions.xxSmallPaddingAll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.smallSpacing),
                  child: Row(
                    children: [
                      CustomText(
                        text: "cod".tr(),
                        textStyle: AppTextStyles.titleLarge,
                        color: AppTheme.getColorScheme(context).onSurface,
                      ),
                      // AppSpacing.horizontal(AppDimensions.smallSpacing),
                      // Icon(
                      //   CupertinoIcons.question_circle,
                      //   size: AppDimensions.smallIconSize,
                      //   color: AppColors.neutral7,
                      // ),
                    ],
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color:
                        AppTheme.getColorScheme(context).surfaceContainerHigh,
                    borderRadius: AppDimensions.mediumBorderRadius,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.smallSpacing,
                    vertical: AppDimensions.largeSpacing,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        text: paymentBloc.codBalance ?? "--",
                        textStyle: AppTextStyles.titleLarge,
                        color: AppColors.appColor,
                      ),
                      // CustomText(
                      //   text: "top_up_cod".tr(),
                      //   textStyle: AppTextStyles.bodyLarge,
                      // ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: AppDimensions.xSmallIconSize,
                        color: AppColors.neutral6,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    final DepositBloc depositBloc = getIt.get();
                    depositBloc.depositAmount =
                        paymentBloc.codAccount?.balance ?? 0;
                    Navigator.pushNamed(context, PathRoutes.codDepositPage);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.smallSpacing),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          "assets/icons/ic_wallet.svg",
                          width: AppDimensions.mediumIconSize,
                          colorFilter: ColorFilter.mode(
                            AppTheme.getColorScheme(context).onSurface,
                            BlendMode.srcIn,
                          ),
                        ),
                        AppSpacing.horizontal(AppDimensions.smallSpacing),
                        CustomText(
                          text: "top_up_cod".tr(),
                          textStyle: AppTextStyles.bodyMedium,
                          color: AppTheme.getColorScheme(context).onSurface,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
