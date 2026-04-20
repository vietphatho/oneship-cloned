import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/general_information_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/general_information_state.dart';

class ShipperDetailRatingSession extends StatelessWidget {
  const ShipperDetailRatingSession({super.key});

  @override
  Widget build(BuildContext context) {
    final GeneralInformationBloc generalInformationBloc =
        getIt.get<GeneralInformationBloc>();
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocConsumer<GeneralInformationBloc, GeneralInformationState>(
      bloc: generalInformationBloc,
      listener: (context, state) {
        if (state is GeneralInformationFetchRatingState) {
          if (state.resource.state == Result.success) {
            UserManager userManager = getIt.get<UserManager>();
            userManager.setRatingDetail(generalInformationBloc.ratingDetail!);
          }
        }
      },
      builder: (context, state) {
        if (generalInformationBloc.ratingDetail?.totalRatings == null ||
            generalInformationBloc.ratingDetail?.totalRatings == 0) {
          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.mediumSpacing,
              vertical: AppDimensions.largeSpacing,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.grey200),
              borderRadius: AppDimensions.smallBorderRadius,
            ),
            child: Column(
              children: [
                SvgPicture.asset(
                  ImagePath.iconDelivery2,
                  width: MediaQuery.of(context).size.width * 0.25,
                ),
                AppSpacing.vertical(AppDimensions.smallSpacing),
                CustomText(
                  text: "no_review".tr(),
                  textAlign: TextAlign.center,
                  textStyle: AppTextStyles.bodyLarge,
                  color: AppColors.neutral6,
                ),
              ],
            ),
          );
        }

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.smallSpacing,
            vertical: AppDimensions.mediumSpacing,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colorScheme.outline),
            borderRadius: AppDimensions.smallBorderRadius,
            color: colorScheme.surface,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: "total_review".tr(),
                    bold: true,
                    textStyle: AppTextStyles.bodyLarge,
                    color: colorScheme.onSurface,
                  ),
                  CustomText(
                    text:
                        "${generalInformationBloc.ratingDetail?.totalRatings ?? 0}",
                    bold: true,
                    textStyle: AppTextStyles.bodyLarge,
                    color: colorScheme.onSurface,
                  ),
                ],
              ),
              AppSpacing.vertical(AppDimensions.xSmallSpacing),
              _ReviewCountByStar(
                star: 5,
                count: generalInformationBloc.ratingDetail?.star5Count ?? 0,
              ),
              _ReviewCountByStar(
                star: 4,
                count: generalInformationBloc.ratingDetail?.star4Count ?? 0,
              ),
              _ReviewCountByStar(
                star: 3,
                count: generalInformationBloc.ratingDetail?.star3Count ?? 0,
              ),
              _ReviewCountByStar(
                star: 2,
                count: generalInformationBloc.ratingDetail?.star2Count ?? 0,
              ),
              _ReviewCountByStar(
                star: 1,
                count: generalInformationBloc.ratingDetail?.star1Count ?? 0,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewCountByStar extends StatelessWidget {
  final int star;
  final int count;
  const _ReviewCountByStar({required this.star, required this.count});

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = AppTheme.isDarkMode(context);

    return Padding(
      padding: AppDimensions.xxxSmallPaddingVertical,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: List.generate(
              star,
              (i) => Icon(
                Icons.star_rounded,
                color:
                    count == 0
                        ? isDarkMode
                            ? AppColors.neutral4
                            : AppColors.neutral7
                        : AppColors.appColor,
                size: AppDimensions.largeIconSize,
              ),
            ),
          ),
          CustomText(
            text: count.toString(),
            textStyle: AppTextStyles.bodyLarge,
            color: AppTheme.getColorScheme(context).onSurface,
          ),
        ],
      ),
    );
  }
}
