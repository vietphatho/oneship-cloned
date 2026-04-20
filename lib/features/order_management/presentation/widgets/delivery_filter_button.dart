import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_state.dart';
import 'package:oneship_mobile/features/order_management/presentation/views/delivery_history_filter_dialog.dart';

class DeliveryHistoryFilterButton extends StatelessWidget {
  const DeliveryHistoryFilterButton({super.key});

  @override
  Widget build(BuildContext context) {
    final OrderManagementBloc orderManagementBloc = getIt.get();

    return IconButton(
      onPressed: () {
        DeliveryHistoryFilterDialog.show(context);
      },
      icon: BlocBuilder<OrderManagementBloc, OrderManagementState>(
        bloc: orderManagementBloc,
        builder: (context, state) {
          return Stack(
            alignment: Alignment.topRight,
            children: [
              const Icon(
                Icons.filter_alt_rounded,
                color: AppColors.neutral3,
                size: AppDimensions.mediumIconSize,
              ),
              if (orderManagementBloc.filter != null)
                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.success,
                  ),
                  width: AppDimensions.xSmallSpacing,
                  height: AppDimensions.xSmallSpacing,
                ),
            ],
          );
        },
      ),
    );
  }
}
