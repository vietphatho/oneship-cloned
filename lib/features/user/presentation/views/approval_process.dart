import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_bloc.dart';

class ApprovalProcess extends StatelessWidget {
  const ApprovalProcess({super.key});

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Scaffold(
      backgroundColor: colorScheme.background,
      body: Container(
        padding: AppDimensions.mediumPaddingAll,
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    ImagePath.iconApprovalProcess,
                    width: 120,
                    height: 120,
                  ),
                  const SizedBox(height: 10),
                  CustomText(text: "profile_pending_title".tr(), bold: true),
                  const SizedBox(height: 10),
                  CustomText(
                    textAlign: TextAlign.center,
                    text: "profile_pending_description".tr(),
                  ),
                ],
              ),
            ),
            SafeArea(
              child: CustomButton.primaryButton(
                onPressed: () {
                  UserBloc userBloc = getIt<UserBloc>();
                  userBloc.fetchUserInfo();

                  Navigator.popUntil(
                    context,
                    (route) => route.settings.name == PathRoutes.masterPage,
                  );
                },
                label: "back_to_home".tr(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
