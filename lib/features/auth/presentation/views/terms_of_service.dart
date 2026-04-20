import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_checkbox_text.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/text_description.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/features/auth/presentation/views/check_commitment_page.dart';

class TermsOfService extends StatefulWidget {
  const TermsOfService({super.key});

  @override
  State<TermsOfService> createState() => _TermsOfServiceState();
}

class _TermsOfServiceState extends State<TermsOfService> {
  List<CheckBoxObject> terms = [];
  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    terms = termsOfServices.map((e) => CheckBoxObject(description: e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      padding: AppDimensions.mediumPaddingAll,
      appBarTitle: "term_of_service".tr(),
      child: Stack(
        children: [
          SizedBox(
            width: AppDimensions.getSize(context).width,
            height: AppDimensions.getSize(context).height,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(text: "Bước 2", bold: true, size: TextSize.h2),
                  AppSpacing.vertical(AppDimensions.mediumSpacing),
                  CustomText(text: termsDescription),
                  const SizedBox(height: AppDimensions.mediumSpacing),
                  ListView.builder(
                    shrinkWrap: true,
                    itemCount: terms.length,
                    itemBuilder: (context, index) {
                      return CustomCheckboxText(
                        isChecked: terms[index].isCheck,
                        onPressed:
                            () => setState(
                              () =>
                                  terms[index].isCheck = !terms[index].isCheck,
                            ),
                        text: terms[index].description,
                      );
                    },
                  ),
                  AppSpacing.vertical(AppDimensions.heightButton),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 16,
            width:
                AppDimensions.getSize(context).width -
                AppDimensions.xxxLargeSpacing,
            child: CustomButton(
              isDisable: terms.any((cmt) => !cmt.isCheck),
              onPressed: () {
                Navigator.pushNamed(context, PathRoutes.registerPage);
              },
              label: "continue".tr(),
            ),
          ),
        ],
      ),
    );
  }
}
