import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/cod_card.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/transaction_history_card.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/wallet_card.dart';

class WalletAndPaymentPage extends StatefulWidget {
  const WalletAndPaymentPage({super.key, this.hasLeading = true});

  final bool hasLeading;

  @override
  State<WalletAndPaymentPage> createState() => _WalletAndPaymentPageState();
}

class _WalletAndPaymentPageState extends State<WalletAndPaymentPage> {
  final PaymentBloc _paymentBloc = getIt.get<PaymentBloc>();

  @override
  void initState() {
    super.initState();
    _paymentBloc.init();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      safeBottom: false,
      isBack: widget.hasLeading,
      appBarTitle: "wallet_and_payment".tr(),
      padding: AppDimensions.mediumPaddingHorizontal,
      child: SingleChildScrollView(
        padding: AppDimensions.largePaddingVertical,
        child: Column(
          children: [
            const WalletCard(),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            const CodCard(),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, PathRoutes.paymentMethodPage);
              },
              child: CustomCard(
                padding: AppDimensions.mediumPaddingAll,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomText(
                      text: "payment_method".tr(),
                      textStyle: AppTextStyles.titleLarge,
                      color: AppTheme.getColorScheme(context).onSurface,
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: AppDimensions.xSmallIconSize,
                      color: AppColors.neutral6,
                    ),
                  ],
                ),
              ),
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            const TransactionHistoryCard(),
          ],
        ),
      ),
    );
  }
}
