// ignore_for_file: constant_identifier_names

class PathRoutes {
  static const String splashPage = '/';
  static const String masterPage = '/master_page';
  static const String loginPage = '/login';
  static const String registerPage = '/register';
  static const String onboardingPage = '/onboarding';
  static const String otpRegisterPage = '/otp_register';
  static const String checkCommitmentPage = '/commit_page';
  static const String termsOfService = '/terms_of_service';
  static const String forgotPasswordPage = '/forgot_password';
  static const String changePwdSucceed = '/change_pwd_succeed';
  static const String personalInformation = '/update_information';
  static const String updateIDCard = '/update_id_card';
  static const String updateLicenseDriver = '/update_license_driver';
  static const String contactInformation = '/update_contact_information';
  static const String updateBankAccount = '/update_bank_account';
  static const String approvalProcessPage = '/approval_process';

  // Orders
  static const String confirmShipment = '/confirm_shipment';
  static const String checkQuantityPackage = '/check_quantity_package';
  static const String singlePackageCheckingPage =
      'confirm_shipment/check_quantity_package';
  static const String confirmOrderPickup = '/confirm_order_pickup';
  static const String cameraPreviewPackage = '/cameraPreviewPackage';
  static const String confirmPickupSuccess = '/confirm_pickup_success';
  static const String registerSuccessPage = '/register_success';
  static const String reportErrorOrder = '/report_error_order';
  static const String confirmDeliveryCompleted = '/confirm_delivery_completed';
  static const String cameraPage = "/camera";
  static const String photoViewPage = '/photo_view';
  static const String orderHistory = '/order_history';
  static const String nearbyHubs = '/nearby_hubs';
  static const String ordersScanningPage = '/orders_scanning';
  static const String packageScanningPage =
      '/confirm_shipment/package_scanning';
  static const String confirmTakeOverPage = "/master_page/confirm_take_over";

  // Profile Management
  static const String profileManagementPage = '/profile_management';
  static const String notificationSettingPage =
      '/profile_management/notification_settings';
  static const String supportCenterPage = '/profile_management/support_center';
  static const String questionsPage = '/profile_management/questions';
  static const String profileInfoPage = '/profile_management/profile_info';
  static const String profileSecurityPage =
      '/profile_management/profile_security';
  static const String changePasswordPhoneNumberVerificationPage =
      '/profile_management/profile_security/change_password_phoneNumber_verification';
  static const String changePasswordInputPage =
      '/profile_management/profile_security/change_password_input';
  static const String changePasswordResultPage =
      '/profile_management/profile_security/change_password_input/change_password_result';
  static const String changePasswordPage =
      '/profile_management/profile_security/change_password';
  static const String createSecondPasswordPage =
      '/profile_management/profile_security/create_second_password';
  static const String changeSecondPasswordPage =
      '/profile_management/profile_security/change_second_password';

  // Wallet and Payments
  static const String walletAndPaymentPage = '/wallet_and_payment';
  static const String depositMarginPage = '/wallet_and_payment/deposit_margin';
  static const String withdrawPage = '/wallet_and_payment/withdraw';
  static const String codDepositPage = '/wallet_and_payment/cod_deposit';
  static const String paymentMethodPage = '/wallet_and_payment/payment_method';
  static const String addPaymentAccountPage =
      '/wallet_and_payment/add_payment_account';
  static const String transactionHistoryPage =
      '/wallet_and_payment/transaction_history';
  static const String codHistoryPage = '/wallet_and_payment/cod_history';
  static const String withdrawHistoryPage =
      '/wallet_and_payment/withdraw_history';

  // Income statistic report
  static const String incomeStatisticReportPage = '/income_statistic_report';

  // Others
  static const String ordersHistoryPage = '/orders_history';
  static const String customerSignature = '/customer_signature';
  static const String themeOptionsPage = '/theme_options';
  static const String sosPage = '/master_page/sos';
}
