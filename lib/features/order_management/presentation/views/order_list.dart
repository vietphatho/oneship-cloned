import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_tab_bar.dart';
import 'package:oneship_mobile/core/base/components/empty_data_widget.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/configuration_management.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_event.dart';
import 'package:oneship_mobile/features/home/presentation/views/combine_order_dialog.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/order_information.dart';
import 'package:oneship_mobile/features/order_management/presentation/views/canceled_orders_list_view.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/item_order_shipping.dart';

class OrderList extends StatefulWidget {
  const OrderList({super.key});

  @override
  State<OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<OrderList>
    with SingleTickerProviderStateMixin {
  final DeliveryBloc _deliveryBloc = getIt.get();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      safeBottom: false,
      appBarTitle: "order_list".tr(),
      isBack: false,
      child: BlocBuilder<DeliveryBloc, DeliveryState>(
        bloc: _deliveryBloc,
        builder: (context, state) {
          if (_deliveryBloc.orderShippings.isEmpty &&
              _deliveryBloc.canceledOrders.isEmpty) {
            return const EmptyDataWidget(
              title: "empty_order",
              assetPath: ImagePath.iconPackageOrder,
              message: "empty_order_message",
            );
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.mediumSpacing,
                  vertical: AppDimensions.xSmallSpacing,
                ),
                child: CustomTabBar(
                  tabs: [
                    Tab(text: "delivering_order".tr()),
                    Tab(text: "returned_delayed_order".tr()),
                  ],
                  tabController: _tabController,
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _OrderShippings(_deliveryBloc.orderShippings),
                    const CanceledOrdersListView(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CombineInfo extends StatelessWidget {
  const _CombineInfo();

  @override
  Widget build(BuildContext context) {
    final DeliveryBloc deliveryBloc = getIt.get();
    final HomeBloc homeBloc = getIt.get();

    return BlocBuilder<DeliveryBloc, DeliveryState>(
      bloc: deliveryBloc,
      builder: (context, state) {
        if (!deliveryBloc.hasCombinePackage) return Container();

        return Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.smallSpacing),
          padding: AppDimensions.smallPaddingAll,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.savingsBlue),
            color: AppColors.info.valueOpacity(0.3),
            borderRadius: AppDimensions.mediumBorderRadius,
          ),
          child: Column(
            children: [
              HeaderShipInfo(package: deliveryBloc.currentPackage!),
              AppSpacing.vertical(AppDimensions.smallSpacing),
              if (ConfigurationManagement.incomeVisibility) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(text: "shipper_actually_received".tr()),
                    CustomText(
                      text:
                          "${StringUtils.formatCurrency(deliveryBloc.currentPackage!.shippingFee)} VNĐ",
                      bold: true,
                      color: AppColors.appColor,
                      size: TextSize.h4,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(text: "cash_collected_from_customers".tr()),
                  CustomText(
                    text:
                        "${StringUtils.formatCurrency(deliveryBloc.currentPackage!.cod)} VNĐ",
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    homeBloc.add(const NavigateIndexBottomEvent(0));
                    MergePkgsConfirmDialog.show(context);
                  },
                  child: CustomText(
                    text: "view_details".tr(),
                    color: AppColors.primary,
                    bold: true,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrderShippings extends StatelessWidget {
  final List<OrderModel> orders;
  const _OrderShippings(this.orders);

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const EmptyDataWidget(
        title: "empty_order",
        assetPath: ImagePath.iconPackageOrder,
        message: "empty_order_message",
      );
    }
    final totalOrders = getIt<DeliveryBloc>().totalOrderQuantity;
    return Padding(
      padding: AppDimensions.mediumPaddingHorizontal,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const _CombineInfo(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(text: "delivered_count".tr()),
                CustomText(text: "${totalOrders - orders.length}/$totalOrders"),
              ],
            ),
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
            ...orders.mapIndexed(
              (index, order) => ItemOrderShipping(order: order, index: index),
            ),
          ],
        ),
      ),
    );
  }
}
