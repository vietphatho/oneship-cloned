import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_list_view_refresher.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_state.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/delivery_filter_button.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/item_order_card.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

class OrdersHistoryPage extends StatefulWidget {
  const OrdersHistoryPage({super.key});

  @override
  State<OrdersHistoryPage> createState() => _OrdersHistoryPageState();
}

class _OrdersHistoryPageState extends State<OrdersHistoryPage> {
  final OrderManagementBloc _orderManagementBloc = getIt.get();
  final RefreshController _refreshController = RefreshController();

  void _onRefresh() {
    _orderManagementBloc.fetchDeliveryHistory();
  }

  void _onLoadMore() async {
    if (!_orderManagementBloc.hasMoreData) {
      _refreshController.loadNoData();
      await Future.delayed(Durations.extralong4);
      _refreshController.loadComplete();
    }
    _orderManagementBloc.loadMoreDeliveryHistory();
  }

  @override
  void initState() {
    super.initState();
    _orderManagementBloc.fetchDeliveryHistory();
  }

  @override
  void dispose() {
    super.dispose();
    _refreshController.dispose();
    _orderManagementBloc.filter = null;
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      appBarTitle: "orders_history".tr(),
      iconRight: const DeliveryHistoryFilterButton(),
      child: BlocConsumer<OrderManagementBloc, OrderManagementState>(
        bloc: _orderManagementBloc,
        listenWhen: (_, state) => state is OrderManagementFetchedState,
        listener: _handleListener,
        buildWhen: (_, state) => state is OrderManagementFetchedState,
        builder: (context, state) {
          return CustomListViewRefresher(
            controller: _refreshController,
            enablePullUp: true,
            onRefresh: _onRefresh,
            onLoading: _onLoadMore,
            itemBuilder:
                (context, index) => ItemOrderCard(
                  record: _orderManagementBloc.deliveryHistory[index],
                ),
            separatorBuilder:
                (context, index) =>
                    AppSpacing.vertical(AppDimensions.xSmallSpacing),
            itemCount: _orderManagementBloc.deliveryHistory.length,
          );
        },
      ),
    );
  }

  void _handleListener(BuildContext context, OrderManagementState state) {
    if (state is OrderManagementFetchedState) {
      switch (state.resource.state) {
        case Result.loading:
          if (!_refreshController.isRefresh) {
            _refreshController.requestRefresh();
          }
          break;
        case Result.success:
          _refreshController
            ..refreshCompleted()
            ..loadComplete();
          break;
        case Result.error:
          _refreshController
            ..refreshFailed()
            ..loadFailed();
      }
    }
  }
}
