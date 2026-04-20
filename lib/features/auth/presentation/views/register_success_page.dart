import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';

class RegisterSuccessPage extends StatelessWidget {
  const RegisterSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      isBack: false,
      appBarTitle: "register_successfully".tr(),
      child: Container(
        padding: AppDimensions.mediumPaddingAll,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.green100,
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Icon(
                Icons.check,
                color: AppColors.green600,
                size: 20,
              ),
            ),
            const SizedBox(height: 10),
            CustomText(text: "register_account_successfully".tr(), bold: true),
            const SizedBox(height: 10),
            const CustomText(
              textAlign: TextAlign.center,
              text: "Vui lòng đăng nhập lại để sử dụng dịch vụ",
            ),
            const SizedBox(height: 20),
            CustomButton(
              onPressed: () {
                Navigator.popUntil(
                  context,
                  (route) => route.settings.name == PathRoutes.loginPage,
                );
              },
              label: "login".tr(),
            ),
          ],
        ),
      ),
    );
  }
}
