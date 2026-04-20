import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_empty_data_widget.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/services/location_manager.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_event.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_management_state.dart';
import 'package:oneship_mobile/features/order_management/presentation/widgets/nearby_hub_card.dart';
import 'package:vietmap_flutter_gl/vietmap_flutter_gl.dart';

class NearbyHubsPage extends StatefulWidget {
  const NearbyHubsPage({super.key});

  @override
  State<NearbyHubsPage> createState() => _NearbyHubsPageState();
}

class _NearbyHubsPageState extends State<NearbyHubsPage> {
  final OrderManagementBloc _orderManagementBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    LatLng? currentLocation = LocationManager.currentLocation;
    if (currentLocation != null) {
      _orderManagementBloc.fetchNearbyHubs(currentLocation);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder(
      bloc: _orderManagementBloc,
      buildWhen:
          (_, state) =>
              state is OrderManagementGetNearbyHubsState ||
              (state is OrderManagementDataChangedState &&
                  state.event ==
                      OrderManagementDataChangeEvent.selectedHubChanged),
      builder: (context, state) {
        return ScreenMain(
          appBarTitle: "nearby_hubs".tr(),
          child:
              _orderManagementBloc.nearbyHub.isEmpty
                  ? const CustomEmptyDataWidget()
                  : Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          itemCount: _orderManagementBloc.nearbyHub.length,
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.mediumSpacing,
                            vertical: AppDimensions.smallSpacing,
                          ),
                          itemBuilder:
                              (context, index) => NearbyHubCard(
                                hub: _orderManagementBloc.nearbyHub[index],
                                isSelected:
                                    _orderManagementBloc.selectedHub != null &&
                                    _orderManagementBloc.selectedHub?.shopId ==
                                        _orderManagementBloc
                                            .nearbyHub[index]
                                            .shopId,
                                onTap: (hub) {
                                  _orderManagementBloc.selectedHub = hub;
                                },
                              ),
                          separatorBuilder:
                              (context, index) => const SizedBox(
                                height: AppDimensions.smallSpacing,
                              ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.mediumSpacing,
                          vertical: AppDimensions.mediumSpacing,
                        ),
                        child: CustomButton.primaryButton(
                          label: "view_route".tr(),
                          onPressed:
                              _orderManagementBloc.selectedHub == null
                                  ? null
                                  : _onViewHub,
                        ),
                      ),
                    ],
                  ),
        );
      },
    );
  }

  void _onViewHub() {
    Navigator.pop(context);
    Future.delayed(Durations.short2).then((_) {
      final HomeBloc homeBloc = getIt<HomeBloc>();
      final DeliveryBloc deliveryBloc = getIt<DeliveryBloc>();
      homeBloc.redirectBottomNavigationView(0);
      if (_orderManagementBloc.selectedHubCoor != null) {
        deliveryBloc.addHubMarker(_orderManagementBloc.selectedHubCoor!);
      }
    });
  }
}
