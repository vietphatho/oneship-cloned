import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_tab_bar.dart';
import 'package:oneship_mobile/features/payment/data/consts/payment_enum.dart';

class PaymentTabBar extends StatelessWidget {
  const PaymentTabBar({super.key, required TabController tabController})
    : _tabController = tabController;

  final TabController _tabController;

  @override
  Widget build(BuildContext context) {
    return CustomTabBar(
      tabController: _tabController,
      tabs:
          PaymentMethod.values
              .map(
                (e) => Tab(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(e.icon),
                      AppSpacing.horizontal(AppDimensions.smallSpacing),
                      Text(e.name.tr(), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              )
              .toList(),
    );
  }
}
