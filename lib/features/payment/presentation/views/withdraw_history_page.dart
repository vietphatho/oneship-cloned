import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_list_view_refresher.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/withdraw_state.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/transaction_history_item.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class WithdrawHistoryPage extends StatefulWidget {
  const WithdrawHistoryPage({super.key});

  @override
  State<WithdrawHistoryPage> createState() => _WithdrawHistoryPageState();
}

class _WithdrawHistoryPageState extends State<WithdrawHistoryPage> {
  final WithdrawBloc _withdrawBloc = getIt.get();

  final RefreshController _refreshController = RefreshController();

  void _onRefresh() {
    _withdrawBloc.fetchWithdrawHistory();
  }

  void _onLoadMore() {
    if (_withdrawBloc.hasNoMoreData) {
      _refreshController.loadNoData();
      return;
    }
    _withdrawBloc.loadMoreWithdrawHistory();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WithdrawBloc, WithdrawState>(
      bloc: _withdrawBloc,
      listener: _handleListener,
      buildWhen: (previous, current) => current is WithdrawHistoryFetchedState,
      builder: (context, state) {
        return ScreenMain(
          appBarTitle: "withdraw_history".tr(),
          child: CustomListViewRefresher(
            controller: _refreshController,
            onRefresh: _onRefresh,
            onLoading: _onLoadMore,
            itemBuilder:
                (context, index) => TransactionHistoryItem(
                  record: _withdrawBloc.withdrawHistory[index],
                ),
            separatorBuilder: (context, index) => const Divider(),
            itemCount: _withdrawBloc.withdrawHistory.length,
            enablePullUp: true,
          ),
        );
      },
    );
  }

  void _handleListener(BuildContext context, WithdrawState state) {
    if (state is WithdrawHistoryFetchedState) {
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
