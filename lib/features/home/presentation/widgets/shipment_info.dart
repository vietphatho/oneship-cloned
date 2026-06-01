import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/routes/route_observer_page.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/compact_shipment_info.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/expand_shipment_info.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_state.dart';

class ShipmentInfo extends StatefulWidget {
  const ShipmentInfo({super.key});

  @override
  State<ShipmentInfo> createState() => _ShipmentInfoState();
}

class _ShipmentInfoState extends State<ShipmentInfo> {
  final OrderScanningBloc _orderScanningBloc = getIt.get();
  bool isExpand = false;

  void _handleExpand() {
    setState(() {
      isExpand = !isExpand;
    });
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocListener<OrderScanningBloc, OrderScanningState>(
      bloc: _orderScanningBloc,
      listener: _handleListener,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.smallSpacing,
            vertical: AppDimensions.xSmallSpacing,
          ),
          margin: AppDimensions.xSmallPaddingHorizontal,
          decoration: BoxDecoration(
            color: AppTheme.getColorScheme(context).surface,
            borderRadius: const BorderRadius.all(
              Radius.circular(AppDimensions.largeRadius),
            ),
            boxShadow: [BoxShadow(color: colorScheme.shadow, blurRadius: 12)],
          ),
          child:
              !isExpand
                  ? CompactShipmentInfo(onTap: _handleExpand)
                  : ExpandShipmentInfo(onTap: _handleExpand),
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, OrderScanningState state) {
    if (state is OrderScanningGetListState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          if (RouteObserverPage.currentRoute !=
              PathRoutes.singlePackageCheckingPage) {
            Navigator.pushNamed(context, PathRoutes.singlePackageCheckingPage);
          }

          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    }
  }
}
