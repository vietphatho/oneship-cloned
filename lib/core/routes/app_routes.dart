import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/views/camera_page.dart';
import 'package:oneship_mobile/core/base/views/incoming_feature_page.dart';
import 'package:oneship_mobile/core/base/views/master_page.dart';
import 'package:oneship_mobile/core/base/views/photo_view_page.dart';
import 'package:oneship_mobile/core/base/views/theme_options_page.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/features/auth/presentation/views/change_pwd_succeed.dart';
import 'package:oneship_mobile/features/auth/presentation/views/check_commitment_page.dart';
import 'package:oneship_mobile/features/auth/presentation/views/login_page.dart';
import 'package:oneship_mobile/features/auth/presentation/views/otp_register_page.dart';
import 'package:oneship_mobile/features/auth/presentation/views/register_page.dart';
import 'package:oneship_mobile/features/auth/presentation/views/register_success_page.dart';
import 'package:oneship_mobile/features/auth/presentation/views/terms_of_service.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/camera_preview_package.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/confirm_delivery_completed_page.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/confirm_order_pickup.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/confirm_pickup_completed_page.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/confirm_signature_page.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/confirm_take_over_page.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/orders_checking_qty_page.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/orders_scanning_page.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/package_scanning_page.dart';
import 'package:oneship_mobile/features/delivery/presentation/views/report_error_order.dart';
import 'package:oneship_mobile/features/forgot_password/presentation/views/forgot_password_page.dart';
import 'package:oneship_mobile/features/home/presentation/views/sos_page.dart';
import 'package:oneship_mobile/features/income_statistic_report/presentation/views/income_statistic_report_page.dart';
import 'package:oneship_mobile/features/order_management/presentation/views/nearby_hubs_page.dart';
import 'package:oneship_mobile/features/order_management/presentation/views/orders_history_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/add_payment_account_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/cod_deposit_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/cod_history_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/deposit_margin_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/payment_method_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/transaction_history_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/wallet_and_payment_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/withdraw_history_page.dart';
import 'package:oneship_mobile/features/payment/presentation/views/withdraw_page.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/change_password_page.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/change_second_password_page.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/create_second_password_page.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/notification_setting_page.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/profile_info_page.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/profile_security_page.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/questions_page.dart';
import 'package:oneship_mobile/features/profile_management/presentation/views/support_center_page.dart';
import 'package:oneship_mobile/features/splash/presentation/views/onboarding_page.dart';
import 'package:oneship_mobile/features/splash/presentation/views/splash_page.dart';
import 'package:oneship_mobile/features/user/presentation/views/approval_process.dart';
import 'package:oneship_mobile/features/user/presentation/views/bank_account.dart';
import 'package:oneship_mobile/features/user/presentation/views/contact_information.dart';
import 'package:oneship_mobile/features/user/presentation/views/personal_information.dart';
import 'package:oneship_mobile/features/user/presentation/views/update_driving_license.dart';
import 'package:oneship_mobile/features/user/presentation/views/update_id_card.dart';

class AppRoutes {
  AppRoutes._();
  static Route<dynamic> generateRoutes(RouteSettings settings) {
    switch (settings.name) {
      case PathRoutes.splashPage:
        return _buildRoute(const SplashPage(), settings);
      case PathRoutes.loginPage:
        return _buildRoute(const LoginPage(), settings);
      case PathRoutes.registerPage:
        return _buildRoute(const RegisterPage(), settings);
      case PathRoutes.onboardingPage:
        return _buildRoute(const OnboardingPage(), settings);
      case PathRoutes.otpRegisterPage:
        return _buildRoute(const OtpRegisterPage(), settings);
      case PathRoutes.checkCommitmentPage:
        return _buildRoute(const CheckCommitmentPage(), settings);
      case PathRoutes.termsOfService:
        return _buildRoute(const TermsOfService(), settings);
      case PathRoutes.forgotPasswordPage:
        return _buildRoute(const ForgotPasswordPage(), settings);
      case PathRoutes.changePwdSucceed:
        return _buildRoute(const ChangePwdSucceed(), settings);
      case PathRoutes.personalInformation:
        return _buildRoute(const PersonalInformation(), settings);
      case PathRoutes.updateIDCard:
        return _buildRoute(const UpdateIdCard(), settings);
      case PathRoutes.updateLicenseDriver:
        return _buildRoute(const UpdateDrivingLicense(), settings);
      case PathRoutes.contactInformation:
        return _buildRoute(const ContactInformation(), settings);
      case PathRoutes.updateBankAccount:
        return _buildRoute(const BankAccount(), settings);
      case PathRoutes.approvalProcessPage:
        return _buildRoute(const ApprovalProcess(), settings);
      // case PathRoutes.confirmShipment:
      //   return _buildRoute(const ConfirmShipment(), settings);
      case PathRoutes.masterPage:
        return _buildRoute(const MasterPage(), settings);
      case PathRoutes.sosPage:
        return _buildRoute(const SosPage(), settings);

      // Orders
      case PathRoutes.singlePackageCheckingPage:
        return _buildRoute(const OrdersCheckingQtyPage(), settings);
      case PathRoutes.confirmOrderPickup:
        return _buildRoute(const ConfirmOrderPickup(), settings);
      case PathRoutes.ordersHistoryPage:
        return _buildRoute(const OrdersHistoryPage(), settings);
      case PathRoutes.nearbyHubs:
        return _buildRoute(const NearbyHubsPage(), settings);
      case PathRoutes.confirmTakeOverPage:
        return _buildRoute(const ConfirmTakeOverPage(), settings);
      case PathRoutes.cameraPreviewPackage:
        return _buildRoute(const CameraPreviewPackage(), settings);
      case PathRoutes.confirmPickupSuccess:
        return _buildRoute(const ConfirmPickupCompletedPage(), settings);
      case PathRoutes.ordersScanningPage:
        Map? arg = settings.arguments as Map?;
        return _buildRoute<String?>(
          OrdersScanningPage(onScanned: arg?[OrdersScanningPage.callbackKey]),
          settings,
        );
      case PathRoutes.packageScanningPage:
        return _buildRoute<String?>(const PackageScanningPage(), settings);

      // Profile
      case PathRoutes.notificationSettingPage:
        return _buildRoute(const NotificationSettingPage(), settings);
      case PathRoutes.profileInfoPage:
        return _buildRoute(const ProfileInfoPage(), settings);
      case PathRoutes.profileSecurityPage:
        return _buildRoute(const ProfileSecurityPage(), settings);
      case PathRoutes.changePasswordPage:
        return _buildRoute(const ChangePasswordPage(), settings);
      case PathRoutes.createSecondPasswordPage:
        return _buildRoute(const CreateSecondPasswordPage(), settings);
      case PathRoutes.changeSecondPasswordPage:
        return _buildRoute(const ChangeSecondPasswordPage(), settings);
      case PathRoutes.questionsPage:
        return _buildRoute(const QuestionsPage(), settings);
      case PathRoutes.supportCenterPage:
        return _buildRoute(const SupportCenterPage(), settings);
      case PathRoutes.registerSuccessPage:
        return _buildRoute(const RegisterSuccessPage(), settings);

      // Wallet and Payments
      case PathRoutes.walletAndPaymentPage:
        return _buildRoute(const WalletAndPaymentPage(), settings);
      case PathRoutes.depositMarginPage:
        return _buildRoute(const DepositMarginPage(), settings);
      case PathRoutes.withdrawPage:
        return _buildRoute(const WithdrawPage(), settings);
      case PathRoutes.codDepositPage:
        return _buildRoute(const CODDepositPage(), settings);
      case PathRoutes.paymentMethodPage:
        return _buildRoute(const PaymentMethodPage(), settings);
      case PathRoutes.addPaymentAccountPage:
        return _buildRoute(const AddPaymentAccountPage(), settings);
      case PathRoutes.transactionHistoryPage:
        return _buildRoute(const TransactionHistoryPage(), settings);
      case PathRoutes.codHistoryPage:
        return _buildRoute(const CodHistoryPage(), settings);
      case PathRoutes.withdrawHistoryPage:
        return _buildRoute(const WithdrawHistoryPage(), settings);

      // Income statistic report
      case PathRoutes.incomeStatisticReportPage:
        return _buildRoute(const IncomeStatisticReportPage(), settings);
      case PathRoutes.reportErrorOrder:
        return _buildRoute(const ReportErrorOrder(), settings);

      // Others
      case PathRoutes.confirmDeliveryCompleted:
        return _buildRoute(const ConfirmDeliveryCompletedPage(), settings);
      case PathRoutes.cameraPage:
        return _buildRoute<String?>(const CameraPage(), settings);
      case PathRoutes.photoViewPage:
        Map arg = settings.arguments as Map;
        return _buildRoute(
          PhotoViewPage(imagePath: arg[PhotoViewPage.imagePathKey]),
          settings,
        );
      case PathRoutes.customerSignature:
        return _buildRoute(const ConfirmSignaturePage(), settings);
      case PathRoutes.themeOptionsPage:
        return _buildRoute(const ThemeOptionsPage(), settings);
      default:
        return _buildRoute(const IncomingFeaturePage(), settings);
    }
  }

  static MaterialPageRoute<T> _buildRoute<T>(
    Widget child,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<T>(
      settings: settings,
      builder: (context) => child,
    );
  }

  // fade transition
  PageRouteBuilder fadeTransitionBuilder({required Widget child}) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final opacity = animation.drive(Tween<double>(begin: 0, end: 1));

        return FadeTransition(opacity: opacity, child: child);
      },
    );
  }

  //  Rotation Transition

  PageRouteBuilder rotationTransitionBuilder({required Widget child}) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final rotation = animation.drive(Tween<double>(begin: 0, end: 1));

        return RotationTransition(turns: rotation, child: child);
      },
    );
  }

  static PageRouteBuilder slideFromBottomRoute(
    Widget page,
    RouteSettings? settings,
  ) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 500),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Hiệu ứng khi push
        final slideIn = Tween<Offset>(
          begin: const Offset(0, 1), // từ dưới màn hình
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation);

        // Hiệu ứng khi pop (back)
        final slideOut = Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(0, 1),
            )
            .chain(CurveTween(curve: Curves.easeInCubic))
            .animate(secondaryAnimation);

        return SlideTransition(
          position: slideIn,
          child: SlideTransition(position: slideOut, child: child),
        );
      },
    );
  }
}
