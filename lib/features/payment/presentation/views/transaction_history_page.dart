import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_list_view_refresher.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_state.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/transaction_history_item.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  final PaymentBloc _paymentBloc = getIt.get();

  final RefreshController _refreshController = RefreshController();

  void _onRefresh() {
    _paymentBloc.fetchTransactionHistory();
  }

  void _onLoadMore() {
    if (_paymentBloc.hasNoMoreData) {
      _refreshController.loadNoData();
      return;
    }
    _paymentBloc.loadMoreTransactionHistory();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PaymentBloc, PaymentState>(
      bloc: _paymentBloc,
      listener: _handleListener,
      buildWhen:
          (previous, current) => current is PaymentGetTransactionHistoryState,
      builder: (context, state) {
        return ScreenMain(
          appBarTitle: "transaction_history".tr(),
          child: CustomListViewRefresher(
            controller: _refreshController,
            onRefresh: _onRefresh,
            onLoading: _onLoadMore,
            itemBuilder:
                (context, index) => TransactionHistoryItem(
                  record: _paymentBloc.transactionHistory[index],
                  onTap: (transactionId) {
                    _paymentBloc.fetchTransactionDetail(transactionId);
                  },
                ),
            separatorBuilder: (context, index) => const Divider(),
            itemCount: _paymentBloc.transactionHistory.length,
            enablePullUp: true,
          ),
        );
      },
    );
  }

  void _handleListener(BuildContext context, PaymentState state) {
    if (state is PaymentGetTransactionHistoryState) {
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
    // else if (state is PaymentTransactionDetailFetchedState) {
    //   switch (state.resource.state) {
    //     case Result.loading:
    //       CustomDialog.showLoadingDialog(context);
    //       break;
    //     default:
    //       CustomDialog.hideLoadingDialog(context);
    //       TransactionDetailDialog.show(context, state.resource.data);
    //       break;
    //   }
    // }
  }
}
