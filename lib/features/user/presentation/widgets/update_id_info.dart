import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_date_time_picker.dart';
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
import 'package:oneship_mobile/core/utils/date_time_utils.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/data/models/model_province.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_event.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/info_card.dart';

class UpdateIdInfo extends StatefulWidget {
  final Function()? onBack;
  const UpdateIdInfo({super.key, this.onBack});

  @override
  State<UpdateIdInfo> createState() => _UpdateIdInfoState();
}

class _UpdateIdInfoState extends State<UpdateIdInfo> {
  final UserDocumentBloc _userDocumentBloc = getIt<UserDocumentBloc>();
  TextEditingController idController = TextEditingController();
  TextEditingController fullNameController = TextEditingController();
  TextEditingController dateOfIssueController = TextEditingController();
  TextEditingController placeOfIssueController = TextEditingController();
  TextEditingController dateOfBirthController = TextEditingController();
  TextEditingController expirationDateController = TextEditingController();
  TextEditingController genderController = TextEditingController();

  final genders = Gender.mapType;
  ProvinceData? _currentProvince;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    var user = _userDocumentBloc.requestDocument;
    idController.text = user.documentNumber!;
    genderController.text = Gender.mapType[user.gender] ?? user.gender ?? "";
    fullNameController.text = user.fullName ?? "";
    dateOfBirthController.text = DateTimeUtils.formatterString(
      user.dateOfBirth,
    );
    dateOfIssueController.text = DateTimeUtils.formatterString(
      user.dateOfIssue,
    );
    placeOfIssueController.text = user.placeOfIssue ?? "";
    expirationDateController.text = DateTimeUtils.formatterString(
      user.expirationDate,
    );
    _currentProvince = RegionData.provinces.firstWhereOrNull(
      (p) => p.name == user.placeOfIssue,
    );
  }

  @override
  void dispose() {
    super.dispose();
    idController.clear();
    dateOfBirthController.clear();
    placeOfIssueController.clear();
    expirationDateController.clear();
    dateOfIssueController.clear();
  }

  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ScreenMain(
        padding: AppDimensions.mediumPaddingAll,
        onPress: widget.onBack,
        appBarTitle: "personal_info_title".tr(),
        child: BlocConsumer<UserDocumentBloc, UserDocumentState>(
          bloc: _userDocumentBloc,
          listener: (context, state) {
            if (state is AddUserDocumentState) {
              final resource = state.resource;
              if (resource.state == Result.loading) {
                CustomDialog.showLoadingDialog(context);
              } else if (resource.state == Result.success) {
                CustomDialog.hideLoadingDialog(context);
                final checkDocument = getIt<UserManager>().documentResult;
                if (checkDocument!.hasDrivingLicense) {
                  Navigator.pushNamed(context, PathRoutes.contactInformation);
                } else {
                  Navigator.pop(context);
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
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(text: "Bước 1", bold: true, size: TextSize.h2),
                      AppSpacing.vertical(AppDimensions.mediumSpacing),
                      InfoCard(
                        onPress: null,
                        title: "cccd_front".tr(),
                        pathImage:
                            _userDocumentBloc.photoPaths[DocumentType
                                .NATIONAL_ID]![PhotoSelector.front]!,
                        height: AppDimensions.getHeightIdCard(),
                      ),
                      const SizedBox(height: 10),
                      InfoCard(
                        onPress: null,
                        pathImage:
                            _userDocumentBloc.photoPaths[DocumentType
                                .NATIONAL_ID]![PhotoSelector.back]!,
                        title: "cccd_back".tr(),
                        height: AppDimensions.getHeightIdCard(),
                      ),
                      AppSpacing.vertical(AppDimensions.xSmallSpacing),
                      CustomTextField(
                        textEditingController: idController,
                        lableText: "Số CCCD/CMND",
                        paddingInput: AppDimensions.xSmallPaddingVertical,
                        hintText: "Số CCCD/CMND",
                        enabled: false,
                        isRequired: true,
                      ),
                      CustomTextField(
                        paddingInput: AppDimensions.xSmallPaddingVertical,
                        textEditingController: fullNameController,
                        lableText: "full_name".tr(),
                        hintText: "full_name".tr(),
                        validator: Validators.validateFullName,
                        isRequired: true,
                        textCapitalization: TextCapitalization.words,
                      ),
                      AppSpacing.vertical(AppDimensions.xSmallSpacing),
                      CustomDateTimePicker(
                        initValue: dateOfIssueController.text,
                        initialDateTime: DateTimeUtils.parseToDateTime(
                          dateOfIssueController.text,
                        ),
                        validator: Validators.validateRequiredText,
                        isRequired: true,
                        label: "issue_date".tr(),
                        hintText: "select_issue_date".tr(),
                        textEditingController: dateOfIssueController,
                        onChanged: (date) {
                          dateOfIssueController.text = date;
                        },
                        lastDate: DateTime.now(),
                      ),
                      AppSpacing.vertical(AppDimensions.xSmallSpacing),
                      CustomDropdownMenu<ProvinceData>(
                        controller: placeOfIssueController,
                        isRequired: true,
                        initialValue: _currentProvince,
                        label: "issue_place".tr(),
                        hintText: "select_issue_place".tr(),
                        validator: (value) {
                          return Validators.validateRequiredText(
                            value?.name ?? "",
                          );
                        },
                        onSelected: (value) {
                          placeOfIssueController.text = value!.name!;
                        },
                        menu:
                            RegionData.provinces
                                .map(
                                  (e) => DropdownMenuEntry(
                                    value: e,
                                    label: e.name!,
                                    labelWidget: CustomText(
                                      text: e.name.toString(),
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                      AppSpacing.vertical(AppDimensions.xSmallSpacing),
                      CustomDateTimePicker(
                        initValue: expirationDateController.text,
                        validator: Validators.validateRequiredText,
                        isRequired: true,
                        label: "expiry_date".tr(),
                        hintText: "select_expiry_date".tr(),
                        textEditingController: expirationDateController,
                        onChanged: (date) {
                          expirationDateController.text = date;
                        },
                        firstDate: DateTime.now(),
                      ),
                      AppSpacing.vertical(AppDimensions.xSmallSpacing),
                      CustomDropdownMenu(
                        validator: (value) {
                          return Validators.validateRequiredText(value ?? "");
                        },
                        initialValue: genderController.text,
                        controller: genderController,
                        isRequired: true,
                        label: "gender".tr(),
                        hintText: "select_gender".tr(),
                        onSelected:
                            (value) => setState(() {
                              genderController.text = value!;
                            }),
                        menu:
                            genders.values
                                .map(
                                  (e) => DropdownMenuEntry(
                                    value: e,
                                    label: e,
                                    labelWidget: CustomText(text: e),
                                  ),
                                )
                                .toList(),
                      ),
                      AppSpacing.vertical(AppDimensions.xSmallSpacing),
                      CustomDateTimePicker(
                        initValue: dateOfBirthController.text,
                        validator: Validators.validateRequiredBirthDate,
                        isRequired: true,
                        label: "birth_date".tr(),
                        hintText: "01/01/1990",
                        initialDateTime: DateTimeUtils.parseToDateTime(
                          dateOfBirthController.text,
                        ),
                        textEditingController: dateOfBirthController,
                        onChanged: (date) {
                          dateOfBirthController.text = date;
                        },
                        lastDate: DateTime.now(),
                      ),
                      AppSpacing.vertical(AppDimensions.largeSpacing),
                      CustomButton.primaryButton(
                        label: "continue".tr(),
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _userDocumentBloc.add(
                              SetDocumentData(
                                _userDocumentBloc.requestDocument.copyWith(
                                  gender:
                                      Gender.mapType.entries
                                          .firstWhere(
                                            (e) =>
                                                e.value ==
                                                genderController.text,
                                          )
                                          .key,
                                  dateOfBirth: DateTimeUtils.formatDate(
                                    dateOfBirthController.text,
                                  ),
                                  dateOfIssue: DateTimeUtils.formatDate(
                                    dateOfIssueController.text,
                                  ),
                                  fullName: fullNameController.text,
                                  expirationDate: DateTimeUtils.formatDate(
                                    expirationDateController.text,
                                  ),
                                  placeOfIssue: placeOfIssueController.text,
                                  documentType: DocumentType.NATIONAL_ID,
                                  files: [
                                    _userDocumentBloc.photoPaths[DocumentType
                                        .NATIONAL_ID]![PhotoSelector.front]!,
                                    _userDocumentBloc.photoPaths[DocumentType
                                        .NATIONAL_ID]![PhotoSelector.back]!,
                                  ],
                                ),
                              ),
                            );
                            _userDocumentBloc.add(const AddUserDocumentEvent());
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
