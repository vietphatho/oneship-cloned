import 'package:oneship_mobile/core/base/base_import_components.dart';

class AverageRatingWidget extends StatefulWidget {
  const AverageRatingWidget({super.key, required this.averageRating});

  final double? averageRating;

  @override
  State<AverageRatingWidget> createState() => _AverageRatingWidgetState();
}

class _AverageRatingWidgetState extends State<AverageRatingWidget> {
  late double averageRating;
  late int fullStarCount;
  late bool hasHalfStar;

  @override
  void initState() {
    super.initState();
    averageRating = widget.averageRating ?? 5;
    if (averageRating == 0) {
      averageRating = 5.0;
    }
    fullStarCount = averageRating.floor();
    hasHalfStar = (averageRating - fullStarCount) != 0;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        CustomText(
          text: averageRating.toStringAsFixed(1),
          textStyle: AppTextStyles.bodyMedium,
          color: AppColors.neutral6,
        ),
        AppSpacing.horizontal(AppDimensions.xSmallSpacing),
        ...List.generate(5, (index) {
          if (index + 1 <= fullStarCount) {
            return const Icon(
              Icons.star_rounded,
              color: AppColors.appColor,
              size: AppDimensions.mediumIconSize,
            );
          } else if (index == fullStarCount && hasHalfStar) {
            return const Icon(
              Icons.star_half_rounded,
              color: AppColors.appColor,
              size: AppDimensions.mediumIconSize,
            );
          } else {
            return const Icon(
              Icons.star_border_rounded,
              color: AppColors.appColor,
              size: AppDimensions.mediumIconSize,
            );
          }
        }),
      ],
    );
  }
}
