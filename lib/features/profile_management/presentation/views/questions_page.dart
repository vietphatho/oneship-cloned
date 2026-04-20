import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/profile_management/data/models/questions_module.dart';
import 'package:oneship_mobile/features/profile_management/presentation/bloc/profile_management_bloc.dart';

class QuestionsPage extends StatefulWidget {
  const QuestionsPage({super.key});

  @override
  State<QuestionsPage> createState() => _QuestionsPageState();

  static const String blocKey = "bloc_key";
}

class _QuestionsPageState extends State<QuestionsPage> {
  final ProfileManagementBloc _profileManagementBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      appBarTitle: "Questions",
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.mediumSpacing,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.largeSpacing,
        ),
        child: Column(
          // crossAxisAlignment: CrossAxisAlignment.start,
          children:
              _profileManagementBloc.questionsModule
                  .map(
                    (session) => Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: AppDimensions.mediumBorderRadius,
                            border: Border.all(color: AppColors.neutral8),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimensions.mediumSpacing,
                            horizontal: AppDimensions.mediumSpacing,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: session.titleKey,
                                textStyle: AppTextStyles.titleMedium,
                                bold: true,
                              ),
                              AppSpacing.vertical(AppDimensions.mediumSpacing),
                              ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemBuilder:
                                    (context, index) => _QuestionItem(
                                      question: session.data![index],
                                    ),
                                separatorBuilder:
                                    (_, index) => const Divider(height: 0),
                                itemCount: session.data?.length ?? 0,
                              ),
                            ],
                          ),
                        ),
                        AppSpacing.vertical(AppDimensions.largeSpacing),
                      ],
                    ),
                  )
                  .toList(),
        ),
      ),
    );
  }
}

class _QuestionItem extends StatelessWidget {
  const _QuestionItem({required this.question});

  final QuestionDetail question;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.smallSpacing),
      child: Row(
        children: [
          Expanded(child: CustomText(text: question.titleKey)),
          const Icon(
            Icons.arrow_forward_ios,
            size: AppDimensions.xSmallIconSize,
            color: AppColors.neutral6,
          ),
        ],
      ),
    );
  }
}
