import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/views/photo_view_page.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/pickup_order_images_bloc.dart';

class PickupOrderImagesSession extends StatefulWidget {
  const PickupOrderImagesSession({super.key, this.onTakePhotoTapped});

  @override
  State<PickupOrderImagesSession> createState() =>
      _PickupOrderImagesSessionState();

  final void Function()? onTakePhotoTapped;
}

class _PickupOrderImagesSessionState extends State<PickupOrderImagesSession> {
  final PickupOrderImagesBloc _pickupOrderImagesBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocBuilder(
      bloc: _pickupOrderImagesBloc,
      builder: (context, state) {
        return SizedBox(
          height: 100,
          child: Row(
            children: [
              ..._pickupOrderImagesBloc.images.map(
                (img) => Expanded(
                  child: _ImageItem(
                    image: File(img),
                    onRemove: (path) {
                      _pickupOrderImagesBloc.removeImg(path);
                    },
                  ),
                ),
              ),

              if (_pickupOrderImagesBloc.images.length < Constant.maxPickUpImgs)
                Expanded(
                  child: GestureDetector(
                    onTap: () => widget.onTakePhotoTapped?.call(),
                    child: Container(
                      padding: AppDimensions.largePaddingVertical,
                      decoration: BoxDecoration(
                        borderRadius: AppDimensions.smallBorderRadius,
                        border: Border.all(color: colorScheme.outline),
                      ),
                      child: Column(
                        children: [
                          SvgPicture.asset(
                            ImagePath.iconCamera,
                            width: AppDimensions.largeIconSize,
                            color: colorScheme.onSurface,
                          ),
                          AppSpacing.vertical(AppDimensions.xSmallSpacing),
                          CustomText(
                            text: "add_photo".tr(),
                            size: TextSize.text,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ImageItem extends StatelessWidget {
  const _ImageItem({required this.image, this.onRemove});

  final File image;
  final void Function(String path)? onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppDimensions.smallSpacing),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: () => _onTap(context),
            child: Hero(
              tag: image.path,
              child: ClipRRect(
                borderRadius: AppDimensions.smallBorderRadius,
                child: Image.file(
                  image,
                  width: double.maxFinite,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned(
            right: -6,
            top: -6,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onRemove?.call(image.path),
              child: Container(
                padding: AppDimensions.xxxSmallPaddingAll,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: AppColors.grey200,
                ),
                child: const Icon(
                  Icons.close,
                  size: AppDimensions.xSmallIconSize,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onTap(BuildContext context) {
    Navigator.pushNamed(
      context,
      PathRoutes.photoViewPage,
      arguments: {PhotoViewPage.imagePathKey: image.path},
    );
  }
}
