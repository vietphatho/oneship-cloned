// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_checkbox_text.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/text_description.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';

class CheckCommitmentPage extends StatefulWidget {
  const CheckCommitmentPage({super.key});

  @override
  State<CheckCommitmentPage> createState() => _CheckCommitmentPageState();
}

class _CheckCommitmentPageState extends State<CheckCommitmentPage> {
  List<CheckBoxObject> commits = [];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    commits =
        commitsDescription.map((e) => CheckBoxObject(description: e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      padding: AppDimensions.mediumPaddingAll,
      appBarTitle: "commit".tr(),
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
                  CustomText(text: "Bước 1", bold: true, size: TextSize.h2),
                  AppSpacing.vertical(AppDimensions.mediumSpacing),
                  ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: commits.length,
                    itemBuilder: (context, index) {
                      return CustomCheckboxText(
                        isChecked: commits[index].isCheck,
                        onPressed:
                            () => setState(
                              () =>
                                  commits[index].isCheck =
                                      !commits[index].isCheck,
                            ),
                        text: commits[index].description,
                      );
                    },
                  ),
                  AppSpacing.vertical(AppDimensions.heightButton),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            width:
                AppDimensions.getSize(context).width -
                AppDimensions.mediumSpacing * 2,
            child: CustomButton(
              isDisable: commits.any((cmt) => !cmt.isCheck),
              onPressed: () {
                Navigator.pushNamed(context, PathRoutes.termsOfService);
              },
              label: "continue".tr(),
            ),
          ),
        ],
      ),
    );
  }
}

class CheckBoxObject {
  String description;
  bool isCheck;
  CheckBoxObject({required this.description, this.isCheck = false});
}
