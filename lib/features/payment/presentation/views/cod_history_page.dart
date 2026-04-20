import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_list_view_refresher.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';
import 'package:oneship_mobile/features/payment/data/models/response/cod_transaction_history_response.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_state.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class CodHistoryPage extends StatefulWidget {
  const CodHistoryPage({super.key});

  @override
  State<CodHistoryPage> createState() => _CodHistoryPageState();
}

class _CodHistoryPageState extends State<CodHistoryPage> {
  final PaymentBloc _paymentBloc = getIt.get();

  final RefreshController _refreshController = RefreshController();

  void _onRefresh() {
    _paymentBloc.fetchCodTransactionHistory();
  }

  void _onLoadMore() {
    if (_paymentBloc.hasNoMoreData) {
      _refreshController.loadNoData();
      return;
    }
    _paymentBloc.loadMoreCodTransactionHistory();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(
      bloc: _paymentBloc,
      listener: _handleListener,
      buildWhen:
          (previous, current) =>
              current is PaymentGetCodTransactionHistoryState,
      builder: (context, state) {
        return ScreenMain(
          appBarTitle: "cod_history".tr(),
          child: CustomListViewRefresher(
            controller: _refreshController,
            onRefresh: _onRefresh,
            onLoading: _onLoadMore,
            itemBuilder:
                (context, index) => _CodTransactionItem(
                  record: _paymentBloc.codTransaction[index],
                ),
            separatorBuilder: (context, index) => const Divider(),
            itemCount: _paymentBloc.codTransaction.length,
            enablePullUp: true,
          ),
        );
      },
    );
  }

  void _handleListener(BuildContext context, PaymentState state) {
    if (state is PaymentGetCodTransactionHistoryState) {
      switch (state.resource.state) {
        case Result.success:
          _refreshController
            ..refreshCompleted()
            ..loadComplete();
          break;
        case Result.error:
          _refreshController
            ..refreshFailed()
            ..loadFailed();
        default:
      }
    }
  }
}

class _CodTransactionItem extends StatelessWidget {
  const _CodTransactionItem({required this.record});

  final CodTransactionHistory record;

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: CustomText(
                text: record.description,
                textStyle: AppTextStyles.bodyLarge,
                fontWeight: FontWeight.w500,
                color: isDarkMode ? AppColors.neutral7 : AppColors.neutral3,
                maxLine: 2,
                // color: record.enumType.highlighColor,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CustomText(
                  text: record.amountInText,
                  textStyle: AppTextStyles.bodyLarge,
                  fontWeight: FontWeight.w500,
                  color: record.enumType.highlighColor,
                ),
                AppSpacing.vertical(AppDimensions.xSmallSpacing),
                _StatusTag(record: record),
              ],
            ),
          ],
        ),
        AppSpacing.vertical(AppDimensions.xxSmallSpacing),
        CustomText(
          text: DateTimeUtils.formatDateTime(record.createdAt?.toLocal()),
          textStyle: AppTextStyles.bodySmall,
          color: AppColors.neutral6,
        ),
      ],
    );
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.record});

  final CodTransactionHistory record;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.xSmallSpacing,
        vertical: AppDimensions.xxxSmallSpacing,
      ),
      decoration: BoxDecoration(
        color: record.enumStatus.bgColor,
        borderRadius: AppDimensions.mediumBorderRadius,
      ),
      child: Row(
        children: [
          CustomText(
            text: record.status?.tr(),
            textStyle: AppTextStyles.bodySmall,
            color: record.enumStatus.color,
          ),
          AppSpacing.horizontal(AppDimensions.xxSmallSpacing),
          Icon(
            record.enumStatus.icon,
            size: AppDimensions.xSmallIconSize,
            color: record.enumStatus.color,
          ),
        ],
      ),
    );
  }
}
