import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_date_time_picker.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_dropdown_menu.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/utils/date_time_utils.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_event.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/info_card.dart';

class DrivingLicenseInfo extends StatefulWidget {
  final Function()? onBack;
  final Function()? onNext;
  const DrivingLicenseInfo({super.key, this.onBack, this.onNext});

  @override
  State<DrivingLicenseInfo> createState() => _DrivingLicenseInfoState();
}

class _DrivingLicenseInfoState extends State<DrivingLicenseInfo> {
  final UserDocumentBloc _userDocumentBloc = getIt<UserDocumentBloc>();

  TextEditingController idLicenseController = TextEditingController();
  TextEditingController rankLicenseController = TextEditingController();
  TextEditingController dateOfIssueController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final List<String> _licenseClass = [
    "A1",
    "A2",
    "B1",
    "B2",
    "C",
    "D",
    "E",
    "F",
  ];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    var user = _userDocumentBloc.requestDocument;
    idLicenseController.text = user.documentNumber ?? "";
  }

  @override
  void dispose() {
    super.dispose();
    dateOfIssueController.clear();
    idLicenseController.clear();
    rankLicenseController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ScreenMain(
        padding: AppDimensions.mediumPaddingAll,
        onPress: widget.onBack,
        appBarTitle: "driver_license_card".tr(),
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
                if (checkDocument!.hasNationalId) {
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
                        title: "driver_license_front".tr(),
                        pathImage:
                            _userDocumentBloc.photoPaths[DocumentType
                                .DRIVING_LICENSE]![PhotoSelector.front]!,
                        height: AppDimensions.getHeightIdCard(),
                      ),
                      AppSpacing.vertical(AppDimensions.mediumSpacing),
                      InfoCard(
                        onPress: null,
                        title: "driver_license_back".tr(),
                        pathImage:
                            _userDocumentBloc.photoPaths[DocumentType
                                .DRIVING_LICENSE]![PhotoSelector.back]!,
                        height: AppDimensions.getHeightIdCard(),
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        paddingInput: AppDimensions.xSmallPaddingVertical,
                        textEditingController: idLicenseController,
                        lableText: "Số GPLX",
                        hintText: "Số GPLX",
                        enabled: false,
                        isRequired: true,
                      ),
                      CustomDropdownMenu(
                        validator: (value) {
                          return Validators.validateRequiredText(value ?? "");
                        },
                        label: "license_class".tr(),
                        hintText: "license_class".tr(),
                        isRequired: true,
                        controller: rankLicenseController,
                        menu:
                            _licenseClass
                                .map(
                                  (c) => DropdownMenuEntry(
                                    value: c,
                                    label: c,
                                    labelWidget: CustomText(text: c),
                                  ),
                                )
                                .toList(),
                      ),
                      AppSpacing.vertical(AppDimensions.smallSpacing),
                      CustomDateTimePicker(
                        isRequired: true,
                        validator: Validators.validateRequiredText,
                        textEditingController: dateOfIssueController,
                        label: "issue_date".tr(),
                        hintText: "select_issue_date".tr(),
                        lastDate: DateTime.now(),
                        onChanged: (date) {
                          dateOfIssueController.text = date;
                        },
                      ),
                      AppSpacing.vertical(AppDimensions.xLargeSpacing),
                      CustomButton.primaryButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _userDocumentBloc.add(
                              SetDocumentData(
                                _userDocumentBloc.requestDocument.copyWith(
                                  dateOfIssue: DateTimeUtils.formatDate(
                                    dateOfIssueController.text,
                                  ),
                                  documentType: DocumentType.DRIVING_LICENSE,
                                  documentClass: rankLicenseController.text[0],
                                  files: [
                                    _userDocumentBloc.photoPaths[DocumentType
                                        .DRIVING_LICENSE]![PhotoSelector
                                        .front]!,
                                    _userDocumentBloc.photoPaths[DocumentType
                                        .DRIVING_LICENSE]![PhotoSelector.back]!,
                                  ],
                                ),
                              ),
                            );

                            _userDocumentBloc.add(const AddUserDocumentEvent());
                          }
                        },
                        label: "continue".tr(),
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
