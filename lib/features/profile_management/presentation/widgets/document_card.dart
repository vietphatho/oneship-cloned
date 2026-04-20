import 'package:cached_network_image/cached_network_image.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/views/photo_view_page.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class DocumentCard extends StatelessWidget {
  const DocumentCard({super.key, required this.label, this.imgUrl});

  final String label;
  final String? imgUrl;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: AppDimensions.smallBorderRadius,
        color: colorScheme.surfaceContainerHigh,
      ),
      padding: const EdgeInsets.all(AppDimensions.xxSmallSpacing),
      width: AppDimensions.getScreenWidth(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: label,
            textStyle: AppTextStyles.labelMedium,
            color: colorScheme.onSurface,
          ),
          AppSpacing.vertical(AppDimensions.xSmallSpacing),
          AspectRatio(
            aspectRatio: AppDimensions.ratioIdCard,
            child: GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  PathRoutes.photoViewPage,
                  arguments: {PhotoViewPage.imagePathKey: imgUrl},
                );
              },
              child: Hero(
                tag: imgUrl ?? "",
                child: ClipRRect(
                  borderRadius: AppDimensions.smallBorderRadius,
                  child: CachedNetworkImage(
                    cacheKey: imgUrl,
                    imageUrl: imgUrl ?? '',
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder:
                        (_, __) => Container(color: AppColors.neutral8),
                    errorWidget:
                        (_, __, ___) => Container(
                          color: AppColors.neutral8,
                          child: const Icon(
                            Icons.error,
                            color: AppColors.neutral6,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
