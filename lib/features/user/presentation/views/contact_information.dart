import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_dropdown_menu.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/region_data.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/data/models/model_province.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_user_relative.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_event.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';

class ContactInformation extends StatefulWidget {
  const ContactInformation({super.key});

  @override
  State<ContactInformation> createState() => _ContactInformationState();
}

class _ContactInformationState extends State<ContactInformation> {
  final UserDocumentBloc _userDocumentBloc = getIt();

  TextEditingController relativeNameController = TextEditingController();
  TextEditingController relativePhoneController = TextEditingController();
  TextEditingController relationshipController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController provinceController = TextEditingController();
  TextEditingController wardController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  List<WardData> wards = [];
  List<ProvinceData> provinces = RegionData.provinces;
  Map<String, String> relationships = UserRelationship.relationshipNames;

  @override
  void initState() {
    relativeNameController.text =
        _userDocumentBloc.userRelative.relativeName ?? "";
    relativePhoneController.text =
        _userDocumentBloc.userRelative.phoneNumber ?? "";
    relationshipController.text =
        _userDocumentBloc.userRelative.relationship ?? "";
    addressController.text = _userDocumentBloc.userRelative.fullAddress ?? "";
    provinceController.text = _userDocumentBloc.userRelative.provinceName ?? "";
    wardController.text = _userDocumentBloc.userRelative.wardName ?? "";
    super.initState();
  }

  ProvinceData? _province;
  WardData? _ward;

  @override
  void dispose() {
    super.dispose();
    relationshipController.dispose();
    relativeNameController.dispose();
    relativePhoneController.dispose();
    addressController.dispose();
    provinceController.dispose();
    wardController.dispose();
  }

  bool _checkValidator() {
    if (relationshipController.text.isEmpty ||
        relativeNameController.text.isEmpty ||
        provinceController.text.isEmpty ||
        wardController.text.isEmpty) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ScreenMain(
        padding: AppDimensions.mediumPaddingAll,
        appBarTitle: "contact_info_title".tr(),
        child: BlocConsumer<UserDocumentBloc, UserDocumentState>(
          bloc: _userDocumentBloc,
          listener: (context, state) {
            if (state is CreateUserRelativeState) {
              final resource = state.resource;
              if (resource.state == Result.loading) {
                CustomDialog.showLoadingDialog(context);
              } else if (resource.state == Result.success) {
                CustomDialog.hideLoadingDialog(context);
                final checkDocument = getIt<UserManager>().documentResult;
                if (checkDocument!.hasPaymentCard) {
                  Navigator.popUntil(
                    context,
                    (route) => route.settings.name == PathRoutes.masterPage,
                  );
                } else {
                  Navigator.pushNamed(context, PathRoutes.updateBankAccount);
                }
              } else {
                CustomDialog.hideLoadingDialog(context);
                CustomDialog.showErrorDialog(
                  context,
                  message: resource.message!,
                );
              }
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(text: "Bước 2", bold: true, size: TextSize.h2),
                  AppSpacing.vertical(AppDimensions.mediumSpacing),
                  CustomTextField(
                    paddingInput: AppDimensions.xSmallPaddingVertical,
                    textEditingController: relativeNameController,
                    lableText: "relative_name".tr(),
                    hintText: "enter_relative_name".tr(),
                    isRequired: true,
                    validator: Validators.validateRequiredText,
                    textCapitalization: TextCapitalization.words,
                  ),
                  CustomTextField(
                    paddingInput: AppDimensions.xSmallPaddingVertical,
                    textEditingController: relativePhoneController,
                    lableText: "phone_number".tr(),
                    hintText: "enter_phone_number".tr(),
                    keyboardType: TextInputType.number,
                    isRequired: true,
                    validator: Validators.validateRequiredPhoneNum,
                  ),
                  CustomDropdownMenu<String>(
                    controller: relationshipController,
                    hintText: "select_relationship".tr(),
                    label: "relationship".tr(),
                    isRequired: true,
                    onSelected: (value) {
                      setState(() {
                        relationshipController.text = value!;
                      });
                    },
                    menu:
                        relationships.entries
                            .map(
                              (e) => DropdownMenuEntry(
                                value: e.value,
                                label: e.value,
                                labelWidget: Row(
                                  children: [
                                    CustomText(text: e.value.toString()),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                  ),
                  AppSpacing.vertical(AppDimensions.smallSpacing),
                  CustomDropdownMenu<ProvinceData>(
                    label: "province_city".tr(),
                    isRequired: true,
                    controller: provinceController,
                    hintText: "select_province_city".tr(),
                    onSelected: (value) {
                      setState(() {
                        wardController.clear();
                        _province = value;
                        provinceController.text = value!.name!;
                        wards =
                            RegionData.wards
                                .where((e) => e.provinceCode == value.code)
                                .toList();
                      });
                    },
                    menu:
                        provinces
                            .map(
                              (e) => DropdownMenuEntry(
                                value: e,
                                label: e.name!,
                                labelWidget: CustomText(text: e.name),
                              ),
                            )
                            .toList(),
                  ),
                  AppSpacing.vertical(AppDimensions.smallSpacing),
                  CustomDropdownMenu<WardData>(
                    label: "ward_commune".tr(),
                    isRequired: true,
                    controller: wardController,
                    hintText: "select_ward_commune".tr(),
                    onSelected: (value) {
                      setState(() {
                        wardController.text = value!.name.toString();
                        _ward = value;
                      });
                    },
                    menu:
                        wards
                            .map(
                              (e) => DropdownMenuEntry(
                                value: e,
                                label: e.name!,
                                labelWidget: CustomText(text: e.name),
                              ),
                            )
                            .toList(),
                  ),
                  CustomTextField(
                    isRequired: true,
                    paddingInput: AppDimensions.xSmallPaddingVertical,
                    textEditingController: addressController,
                    lableText: "address".tr(),
                    hintText: "address".tr(),
                    validator: Validators.validateRequiredText,
                  ),
                  AppSpacing.vertical(AppDimensions.mediumSpacing),
                  if (_checkValidator())
                    CustomButton.primaryButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          RequestUserRelative request = RequestUserRelative(
                            relativeName: relativeNameController.text,
                            phoneNumber: relativePhoneController.text,
                            fullAddress: addressController.text,
                            relationship: relationshipController.text,
                            wardCode: _ward?.code,
                            provinceCode: _province?.code,
                            wardName: _ward?.name,
                            provinceName: _province?.name,
                          );
                          _userDocumentBloc.add(
                            CreateUserRelativeEvent(request),
                          );
                        }
                      },
                      label: "continue".tr(),
                    )
                  else
                    CustomButton.secondaryButton(label: "continue".tr()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
