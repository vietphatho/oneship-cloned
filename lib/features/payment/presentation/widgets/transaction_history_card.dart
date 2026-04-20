import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_empty_data_widget.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_state.dart';
import 'package:oneship_mobile/features/payment/presentation/views/transaction_detail_dialog.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/transaction_history_item.dart';

class TransactionHistoryCard extends StatelessWidget {
  const TransactionHistoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final PaymentBloc paymentBloc = getIt.get();
    final int maxItem = 5;

    return BlocConsumer<PaymentBloc, PaymentState>(
      bloc: paymentBloc,
      listener: _handleListener,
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
                  text: "transaction_history".tr(),
                  textStyle: AppTextStyles.titleLarge,
                  color: AppTheme.getColorScheme(context).onSurface,
                ),
              ),
              if (paymentBloc.transactionHistory.isEmpty) ...[
                const CustomEmptyDataWidget(),
              ] else ...[
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.getColorScheme(context).surface,
                    borderRadius: AppDimensions.mediumBorderRadius,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.smallSpacing,
                    vertical: AppDimensions.largeSpacing,
                  ),
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder:
                        (context, index) => TransactionHistoryItem(
                          record: paymentBloc.transactionHistory[index],
                          onTap: (transactionId) {
                            paymentBloc.fetchTransactionDetail(transactionId);
                          },
                        ),
                    separatorBuilder: (context, index) => const Divider(),
                    itemCount:
                        paymentBloc.transactionHistory.length > maxItem
                            ? maxItem
                            : paymentBloc.transactionHistory.length,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      PathRoutes.transactionHistoryPage,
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
                        color: AppTheme.getColorScheme(context).onSurface,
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

  void _handleListener(BuildContext context, PaymentState state) {
    if (state is PaymentTransactionDetailFetchedState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        default:
          CustomDialog.hideLoadingDialog(context);
          TransactionDetailDialog.show(context, state.resource.data);
          break;
      }
    }
  }
}
