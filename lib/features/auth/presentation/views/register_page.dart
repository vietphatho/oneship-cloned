import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_dropdown_menu.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/resource.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/region_data.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/data/models/response/response_gen_otp.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_event.dart';
import 'package:oneship_mobile/features/auth/presentation/bloc/auth_state.dart';
import 'package:oneship_mobile/features/user/data/models/model_province.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final AuthBloc _authBloc = getIt.get();
  TextEditingController nameController = TextEditingController();
  TextEditingController provinceController = TextEditingController();
  TextEditingController wardController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController pwdController = TextEditingController();
  TextEditingController rePwdController = TextEditingController();

  FocusNode _addressNode = FocusNode();
  FocusNode _phoneNode = FocusNode();
  FocusNode _passwordNode = FocusNode();
  FocusNode _confirmPwNode = FocusNode();

  final _formKey = GlobalKey<FormState>();
  final List<ProvinceData> _provinces = RegionData.provinces;
  List<WardData> _wards = [];

  ProvinceData? _province;
  WardData? _ward;

  @override
  void dispose() {
    super.dispose();
    addressController.dispose();
    nameController.dispose();
    phoneController.dispose();
    pwdController.dispose();
    rePwdController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      padding: AppDimensions.mediumPaddingAll,
      appBarTitle: "register".tr(),
      child: BlocListener<AuthBloc, AuthState>(
        bloc: _authBloc,
        listener: _handleListener,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(text: "Bước 3", bold: true, size: TextSize.h2),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    CustomTextField(
                      textEditingController: nameController,
                      lableText: "full_name".tr(),
                      hintText: "enter_full_name".tr(),
                      isRequired: true,
                      validator: Validators.validateFullName,
                      textCapitalization: TextCapitalization.words,
                    ),
                    AppSpacing.vertical(AppDimensions.smallSpacing),
                    CustomDropdownMenu<ProvinceData>(
                      label: "province_city".tr(),
                      isRequired: true,
                      controller: provinceController,
                      validator: (value) {
                        return Validators.validateRequiredText(
                          value?.name ?? "",
                        );
                      },
                      hintText: "select_province_city".tr(),
                      onSelected: (value) {
                        setState(() {
                          wardController.clear();
                          provinceController.text = value!.name.toString();
                          _province = value;
                          _wards =
                              RegionData.wards
                                  .where((e) => e.provinceCode == value.code)
                                  .toList();
                        });
                      },
                      menu:
                          _provinces
                              .map(
                                (e) => DropdownMenuEntry(
                                  value: e,
                                  label: e.name!,
                                  labelWidget: CustomText(text: e.name),
                                ),
                              )
                              .toList(),
                    ),
                    CustomDropdownMenu<WardData>(
                      label: "ward_commune".tr(),
                      isRequired: true,
                      controller: wardController,
                      validator: (value) {
                        return Validators.validateRequiredText(
                          value?.name ?? "",
                        );
                      },
                      hintText: "select_ward_commune".tr(),
                      onSelected: (value) {
                        setState(() {
                          wardController.text = value!.name.toString();
                          _ward = value;
                        });
                      },
                      menu:
                          _wards
                              .map(
                                (e) => DropdownMenuEntry(
                                  value: e,
                                  label: e.name.toString(),
                                  labelWidget: CustomText(text: e.name),
                                ),
                              )
                              .toList(),
                    ),
                    AppSpacing.vertical(AppDimensions.xSmallSpacing),
                    CustomTextField(
                      textEditingController: addressController,
                      node: _addressNode,
                      nextNode: _phoneNode,
                      lableText: "address".tr(),
                      hintText: "enter_address".tr(),
                      isRequired: true,
                      validator: Validators.validateRequiredText,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                    ),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    CustomTextField(
                      textEditingController: phoneController,
                      node: _phoneNode,
                      nextNode: _passwordNode,
                      lableText: "phone_number".tr(),
                      hintText: "enter_phone_number".tr(),
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      isRequired: true,
                      validator: Validators.validateRequiredPhoneNum,
                      textInputAction: TextInputAction.next,
                    ),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    CustomTextField(
                      textEditingController: pwdController,
                      node: _passwordNode,
                      nextNode: _confirmPwNode,
                      lableText: "password".tr(),
                      hintText: "enter_password".tr(),
                      isRequired: true,
                      obscureText: true,
                      validator: Validators.validatePwd,
                      textInputAction: TextInputAction.next,
                    ),
                    AppSpacing.vertical(AppDimensions.mediumSpacing),
                    CustomTextField(
                      textEditingController: rePwdController,
                      node: _confirmPwNode,
                      lableText: "confirm_password".tr(),
                      hintText: "re-enter_password".tr(),
                      isRequired: true,
                      obscureText: true,
                      validator: (value) {
                        return Validators.validateConfirmPW(
                          pwdController.text,
                          value,
                        );
                      },
                      textInputAction: TextInputAction.done,
                    ),
                  ],
                ),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                CustomButton.primaryButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final request = _authBloc.requestRegisterAccount.copyWith(
                        wardCode: _ward?.code,
                        wardName: _ward?.name,
                        provinceCode: _province?.code,
                        provinceName: _province?.name,
                        displayName: nameController.text,
                        fullAddress: addressController.text,
                        userPass: pwdController.text,
                        userPhone: phoneController.text,
                        roleName: UserRole.shipper.name,
                      );
                      _authBloc.add(SetRegisterDataEvent(request));
                      _authBloc.register();
                    }
                  },
                  label: "continue".tr(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, state) {
    if (state is GenOtpCodeState) {
      final resource = state.resource;
      if (resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (resource.state == Result.success) {
        CustomDialog.hideLoadingDialog(context);
        Navigator.pushNamed(context, PathRoutes.otpRegisterPage);
      } else if (resource.state == Result.error) {
        CustomDialog.hideLoadingDialog(context);
        if (_authBloc.otpResource.err != null) {
          final errResult = _authBloc.otpResource.err as OtpError;
          if (errResult.retryAfter != 0) {
            Navigator.pushNamed(context, PathRoutes.otpRegisterPage);
          } else {
            CustomDialog.showErrorDialog(context, message: resource.message!);
          }
        } else {
          CustomDialog.showErrorDialog(context, message: resource.message!);
        }
      }
    }
    if (state is RegisterAccountState) {
      Resource resource = state.resource;
      if (resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (resource.state == Result.success) {
        CustomDialog.hideLoadingDialog(context);
        Navigator.pushNamed(context, PathRoutes.registerSuccessPage);
      } else {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(context, message: resource.message!);
      }
    }
  }
}
