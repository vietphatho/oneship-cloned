import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_empty_data_widget.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_state.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_state.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/transaction_history_item.dart';

class WithdrawHistoryCard extends StatelessWidget {
  const WithdrawHistoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final WithdrawBloc withdrawBloc = getIt.get();

    return BlocBuilder<WithdrawBloc, WithdrawState>(
      bloc: withdrawBloc,
      buildWhen:
          (previous, current) => current is PaymentGetTransactionHistoryState,
      builder: (context, state) {
        return CustomCard(
          padding: AppDimensions.xxSmallPaddingAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(AppDimensions.smallSpacing),
                child: CustomText(
                  text: "withdraw_history".tr(),
                  textStyle: AppTextStyles.titleMedium,
                ),
              ),
              if (withdrawBloc.withdrawHistory.isEmpty) ...[
                const CustomEmptyDataWidget(),
              ] else ...[
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.neutral8,
                    borderRadius: AppDimensions.mediumBorderRadius,
                  ),
                  padding: AppDimensions.largePaddingAll,
                  child: ListView.separated(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder:
                        (context, index) => TransactionHistoryItem(
                          record: withdrawBloc.withdrawHistory[index],
                        ),
                    separatorBuilder:
                        (context, index) => const Divider(color: Colors.white),
                    itemCount: withdrawBloc.withdrawHistory.length,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      PathRoutes.withdrawHistoryPage,
                    );
                  },
                  child: Align(
                    alignment: Alignment.center,
                    child: Padding(
                      padding: const EdgeInsets.all(
                        AppDimensions.xSmallSpacing,
                      ),
                      child: CustomText(
                        text: "view_more".tr(),
                        textStyle: AppTextStyles.bodyMedium,
                        color: AppColors.neutral6,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
