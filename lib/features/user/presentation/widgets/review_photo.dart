import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';
import 'package:oneship_mobile/features/user/presentation/widgets/info_card.dart';

class ReviewPhoto extends StatelessWidget {
  final Function()? onBack;
  final Function()? onNext;
  final String type;
  final PhotoSelector selector;
  const ReviewPhoto({
    super.key,
    this.onBack,
    this.onNext,
    this.type = "",
    required this.selector,
  });

  @override
  Widget build(BuildContext context) {
    final userDocumentBloc = getIt<UserDocumentBloc>();
    return BlocBuilder<UserDocumentBloc, UserDocumentState>(
      bloc: userDocumentBloc,
      builder: (context, state) {
        String photoPath = userDocumentBloc.photoPath;
        return ScreenMain(
          padding: AppDimensions.mediumPaddingAll,
          onPress: onBack,
          appBarTitle: "personal_document".tr(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(text: "Bước 1", bold: true, size: TextSize.h2),
              CustomText(
                text:
                    selector == PhotoSelector.front
                        ? "review_front_image".tr()
                        : "review_back_image".tr(),
                bold: true,
                size: TextSize.h4,
              ),
              const SizedBox(height: 10),
              CustomText(text: "clear_info_requirement".tr()),
              const SizedBox(height: 20),
              InfoCard(
                onPress: null,
                title:
                    selector == PhotoSelector.front
                        ? "type_front".tr(namedArgs: {'type': type})
                        : "type_back".tr(namedArgs: {'type': type}),
                pathImage: photoPath,
                height: AppDimensions.getHeightIdCard(),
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
        );
      },
    );
  }
}
