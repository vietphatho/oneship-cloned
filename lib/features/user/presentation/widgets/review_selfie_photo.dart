import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/info_card.dart';

class ReviewSelfiePhoto extends StatelessWidget {
  final Function()? onBack;
  final Function()? onNext;

  const ReviewSelfiePhoto({super.key, this.onBack, this.onNext});

  @override
  Widget build(BuildContext context) {
    final userDocumentBloc = getIt<UserDocumentBloc>();
    return BlocBuilder<UserDocumentBloc, UserDocumentState>(
      bloc: userDocumentBloc,
      builder: (context, state) {
        String photoPath = userDocumentBloc.selfiePath;
        return ScreenMain(
          padding: AppDimensions.mediumPaddingAll,
          onPress: onBack,
          appBarTitle: "personal_document".tr(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(text: "Bước 1", bold: true, size: TextSize.h2),
                CustomText(
                  text: "Xem lại hình ảnh",
                  bold: true,
                  size: TextSize.h4,
                ),
                const SizedBox(height: 10),
                CustomText(text: "clear_info_requirement".tr()),
                const SizedBox(height: 20),
                InfoCard(
                  onPress: null,
                  title: "Hình ảnh selfie",
                  pathImage: photoPath,
                  height: AppDimensions.getScreenHeight() / 1.75 - 50,
                ),
                const SizedBox(height: 20),
                CustomButton(onPressed: onNext!, label: "continue".tr()),
                const SizedBox(height: 10),
                CustomButton.secondaryButton(
                  label: "retake_photo".tr(),
                  onPressed: onBack!,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
