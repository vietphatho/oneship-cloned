import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_state.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/document_card.dart';
import 'package:oneship_mobile/features/profile_management/presentation/widgets/profile_management_header.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_bloc.dart';

class ProfileInfoPage extends StatefulWidget {
  const ProfileInfoPage({super.key});

  @override
  State<ProfileInfoPage> createState() => _ProfileInfoPageState();
}

class _ProfileInfoPageState extends State<ProfileInfoPage> {
  final ProfileManagementBloc _profileManagementBloc = getIt.get();
  final UserManager _user = getIt.get();
  final UserBloc _userBloc = getIt.get();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneNumController = TextEditingController();
  final TextEditingController _nationalIDController = TextEditingController();
  final TextEditingController _drivingLicenseNumController =
      TextEditingController();
  final TextEditingController _drivingLevelController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = _userBloc.nationalCard?.fullName ?? "";
    _phoneNumController.text = _user.currentUser?.userPhone ?? "";
    _drivingLicenseNumController.text =
        _userBloc.drivingLicense?.documentNumber ?? "";
    _drivingLevelController.text =
        _userBloc.drivingLicense?.documentClass ?? "";
    _nationalIDController.text = _userBloc.nationalCard?.documentNumber ?? "";
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return ScreenMain(
      appBarTitle: "profile_info".tr(),
      padding: AppDimensions.mediumPaddingHorizontal,
      child: BlocBuilder<ProfileManagementBloc, ProfileManagementState>(
        bloc: _profileManagementBloc,
        buildWhen: (_, state) => state is ProfileManagementInittedState,
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AppSpacing.vertical(AppDimensions.largeSpacing),
                const Hero(
                  tag: Constant.profileAvatarHeroKey,
                  child: CustomAvatar(
                    size: AppDimensions.defaultAvatarRadius * 1.8,
                  ),
                ),
                AppSpacing.vertical(AppDimensions.smallSpacing),
                CustomText(
                  text:
                      "${"hello".tr()} ${FunctionUtils.formatLastName(_user.currentUser?.userNicename) ?? _user.currentUser?.userLogin}",
                  textStyle: AppTextStyles.titleMedium,
                  color: colorScheme.onSurface,
                  bold: true,
                ),
                AppSpacing.vertical(AppDimensions.xxxLargeSpacing),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: AppDimensions.mediumBorderRadius,
                    border: Border.all(color: AppColors.neutral8),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.mediumSpacing,
                    horizontal: AppDimensions.smallSpacing,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: "profile_info".tr(),
                        textStyle: AppTextStyles.titleMedium,
                        color: colorScheme.onSurface,
                      ),
                      AppSpacing.vertical(AppDimensions.mediumSpacing),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: AppDimensions.smallBorderRadius,
                          color: colorScheme.surfaceContainerHigh,
                        ),
                        padding: const EdgeInsets.all(
                          AppDimensions.smallSpacing,
                        ),
                        child: CustomText(
                          text: "profile_info_des".tr(),
                          textStyle: AppTextStyles.bodyLarge,
                          color: colorScheme.onSurface,
                          textAlign: TextAlign.justify,
                        ),
                      ),
                      AppSpacing.vertical(AppDimensions.mediumSpacing),
                      Row(
                        children: [
                          Expanded(
                            child: DocumentCard(
                              label: "front_id_card".tr(),
                              imgUrl: _getNationalCardImgs().firstOrNull,
                            ),
                          ),
                          AppSpacing.horizontal(AppDimensions.smallSpacing),
                          Expanded(
                            child: DocumentCard(
                              label: "back_id_card".tr(),
                              imgUrl: _getNationalCardImgs().lastOrNull,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.vertical(AppDimensions.smallSpacing),
                      Row(
                        children: [
                          Expanded(
                            child: DocumentCard(
                              label: "front_driver_license_card".tr(),
                              imgUrl: _getDrivingLicenseImgs().firstOrNull,
                            ),
                          ),
                          AppSpacing.horizontal(AppDimensions.smallSpacing),
                          Expanded(
                            child: DocumentCard(
                              label: "back_driver_license_card".tr(),
                              imgUrl: _getDrivingLicenseImgs().lastOrNull,
                            ),
                          ),
                        ],
                      ),
                      AppSpacing.vertical(AppDimensions.largeSpacing),
                      CustomTextField(
                        lableText: "name".tr(),
                        enabled: false,
                        textEditingController: _nameController,
                      ),
                      AppSpacing.vertical(AppDimensions.smallSpacing),
                      CustomTextField(
                        lableText: "phone_number".tr(),
                        enabled: false,
                        textEditingController: _phoneNumController,
                      ),
                      AppSpacing.vertical(AppDimensions.smallSpacing),
                      CustomTextField(
                        lableText: "national_id".tr(),
                        enabled: false,
                        textEditingController: _nationalIDController,
                      ),
                      AppSpacing.vertical(AppDimensions.smallSpacing),
                      CustomTextField(
                        lableText: "driver_license".tr(),
                        enabled: false,
                        textEditingController: _drivingLicenseNumController,
                      ),
                      AppSpacing.vertical(AppDimensions.smallSpacing),
                      CustomTextField(
                        lableText: "level_driver_license".tr(),
                        enabled: false,
                        textEditingController: _drivingLevelController,
                      ),
                    ],
                  ),
                ),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                const ProfileManagementHeader(),
                AppSpacing.vertical(AppDimensions.xLargeSpacing),
              ],
            ),
          );
        },
      ),
    );
  }

  List<String> _getNationalCardImgs() {
    return _userBloc.nationalCard?.fileUrls
            ?.map((e) => StringUtils.getImageUrl(e.url ?? ""))
            .toList() ??
        [];
  }

  List<String> _getDrivingLicenseImgs() {
    return _userBloc.drivingLicense?.fileUrls
            ?.map((e) => StringUtils.getImageUrl(e.url ?? ""))
            .toList() ??
        [];
  }
}
