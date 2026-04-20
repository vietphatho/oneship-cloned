import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/info_card.dart';

class PersonalInformation extends StatefulWidget {
  const PersonalInformation({super.key});

  @override
  State<PersonalInformation> createState() => _PersonalInformationState();
}

class _PersonalInformationState extends State<PersonalInformation> {
  final UserDocumentBloc _userDocumentBloc = getIt.get();

  @override
  void dispose() {
    super.dispose();
    getIt.resetLazySingleton<UserDocumentBloc>();
  }

  String _documentPath(String type) {
    if (_userDocumentBloc.mapDocumentId[type]!.isEmpty) {
      return "";
    } else {
      return _userDocumentBloc.photoPaths[type]?[PhotoSelector.front] ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      padding: AppDimensions.mediumPaddingAll,
      appBarTitle: "personal_info_title".tr(),
      child: BlocBuilder<UserDocumentBloc, UserDocumentState>(
        bloc: _userDocumentBloc,
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(text: "Bước 1", bold: true, size: TextSize.h2),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                CustomText(
                  text: "personal_info_description".tr(),
                  bold: true,
                  size: TextSize.h4,
                ),
                const SizedBox(height: 30),
                InfoCard(
                  height: AppDimensions.getHeightIdCard(),
                  pathImage: _documentPath(DocumentType.NATIONAL_ID),
                  onPress: () {
                    Navigator.pushNamed(context, PathRoutes.updateIDCard);
                  },
                  title: "CCCD",
                ),
                const SizedBox(height: 20),
                InfoCard(
                  height: AppDimensions.getHeightIdCard(),
                  pathImage: _documentPath(DocumentType.DRIVING_LICENSE),

                  onPress: () {
                    Navigator.pushNamed(
                      context,
                      PathRoutes.updateLicenseDriver,
                    );
                  },
                  title: "driver_license_card".tr(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
