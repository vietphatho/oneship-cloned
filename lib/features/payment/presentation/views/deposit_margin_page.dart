import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/deposit_form_view.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/deposit_margin_qr_view.dart';

class DepositMarginPage extends StatefulWidget {
  const DepositMarginPage({super.key});

  @override
  State<DepositMarginPage> createState() => _DepositMarginPageState();
}

class _DepositMarginPageState extends State<DepositMarginPage>
    with SingleTickerProviderStateMixin {
  final PaymentBloc _paymentBloc = getIt.get();
  final DepositBloc _depositBloc = getIt.get();

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _depositBloc.paymentMethod = _paymentBloc.defaultPaymentMethod;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _depositBloc
      ..depositAmount = 0
      ..transferNote = "";
    getIt.resetLazySingleton<DepositBloc>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      appBarTitle: "deposit_margin".tr(),
      // padding: EdgeInsets.symmetric(horizontal: AppDimensions.mediumSpacing),
      child: Column(
        children: [
          // AppSpacing.vertical(AppDimensions.largeSpacing),
          // Padding(
          //   padding: EdgeInsets.symmetric(
          //     horizontal: AppDimensions.mediumSpacing,
          //   ),
          //   child: PaymentTabBar(tabController: _tabController),
          // ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                DepositFormView(
                  onNext:
                      () => _tabController.animateTo(_tabController.index + 1),
                ),
                DepositMarginQRView(
                  onPrevious:
                      () => _tabController.animateTo(
                        _tabController.previousIndex,
                      ),
                  onConfirm: _depositBloc.submitDepositTransferInfo,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
