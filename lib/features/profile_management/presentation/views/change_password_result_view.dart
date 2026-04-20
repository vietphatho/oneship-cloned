import 'package:oneship_mobile/core/base/base_import_components.dart';

class ChangePasswordResultView extends StatefulWidget {
  const ChangePasswordResultView({super.key});

  @override
  State<ChangePasswordResultView> createState() =>
      _ChangePasswordResultViewState();
}

class _ChangePasswordResultViewState extends State<ChangePasswordResultView> {
  final TextEditingController passwordController = TextEditingController();

  String errorText = "";

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.maxFinite,
          padding: AppDimensions.mediumPaddingAll,
          margin: AppDimensions.mediumPaddingHorizontal,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.neutral8),
          ),
          child: Column(
            children: [
              Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success,
                ),
                padding: AppDimensions.mediumPaddingAll,
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: AppDimensions.largeIconSize,
                ),
              ),
              AppSpacing.vertical(AppDimensions.largeSpacing),
              CustomText(
                text: "change_pw_success_title".tr(),
                bold: true,
                textStyle: AppTextStyles.titleMedium,
              ),
              AppSpacing.vertical(AppDimensions.largeSpacing),
              CustomText(
                text: "change_pw_success_description".tr(),
                textStyle: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              AppSpacing.vertical(AppDimensions.largeSpacing),

              CustomButton.primaryButton(
                label: "complete".tr(),
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
