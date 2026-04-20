import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/pickup_order_images_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/pickup_order_images_state.dart';

class ConfirmTakeOverPage extends StatefulWidget {
  const ConfirmTakeOverPage({super.key});

  @override
  State<ConfirmTakeOverPage> createState() => _ConfirmTakeOverPageState();
}

class _ConfirmTakeOverPageState extends State<ConfirmTakeOverPage> {
  final PickupOrderImagesBloc _pickupOrderImagesBloc = getIt.get();
  final DeliveryBloc _deliveryBloc = getIt.get();

  @override
  void dispose() {
    getIt.resetLazySingleton<PickupOrderImagesBloc>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocListener<DeliveryBloc, DeliveryState>(
      bloc: _deliveryBloc,
      listenWhen: (_, state) => state is DeliveryConfirmTakeOverState,
      listener: _handleListener,
      child: BlocBuilder<PickupOrderImagesBloc, PickupOrderImagesState>(
        bloc: _pickupOrderImagesBloc,
        builder: (context, state) {
          return ScreenMain(
            appBarTitle: "confirm_pickup".tr(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.mediumSpacing,
                    vertical: AppDimensions.xSmallSpacing,
                  ),
                  child: CustomText(
                    text: "sos_images".tr(),
                    textStyle: AppTextStyles.titleLarge,
                    color: colorScheme.onSurface,
                  ),
                ),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                Expanded(
                  child: GridView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.mediumSpacing,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: AppDimensions.smallSpacing,
                          crossAxisSpacing: AppDimensions.smallSpacing,
                        ),
                    itemCount: _pickupOrderImagesBloc.images.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return const _TakePhotoButton();
                      }

                      return _PhotoThumbnail(
                        image: File(_pickupOrderImagesBloc.images[index - 1]),
                        onRemove: _onRemove,
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.mediumSpacing),
                  child: CustomButton.primaryButton(
                    label: "confirm".tr(),
                    onPressed: () {
                      _deliveryBloc.confirmTakeOver(
                        imgs: _pickupOrderImagesBloc.images,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _onRemove(File image) {
    _pickupOrderImagesBloc.removeImg(image.path);
  }

  void _handleListener(BuildContext context, DeliveryState state) {
    if (state is DeliveryConfirmTakeOverState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          Navigator.pop(context);
          _deliveryBloc.refreshExistedPkgData();
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    }
  }
}

class _PhotoThumbnail extends StatelessWidget {
  const _PhotoThumbnail({super.key, required this.image, this.onRemove});

  final File image;
  final void Function(File image)? onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: AppDimensions.largeBorderRadius,
            image: DecorationImage(
              image: Image.file(image).image,
              fit: BoxFit.cover,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => onRemove?.call(image),
          child: const Icon(
            Icons.remove_circle_rounded,
            color: AppColors.expenseRed,
          ),
        ),
      ],
    );
  }
}

class _TakePhotoButton extends StatelessWidget {
  const _TakePhotoButton({super.key});

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);
    final PickupOrderImagesBloc _pickupOrderImagesBloc = getIt.get();

    return CustomAnimatedPressableWidget(
      onTap: () async {
        final path = await Navigator.pushNamed<String?>(
          context,
          PathRoutes.cameraPage,
        );
        if (path != null) _pickupOrderImagesBloc.addImg(path);
      },
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          borderRadius: AppDimensions.largeBorderRadius,
        ),
        padding: AppDimensions.xLargePaddingAll,
        child: SvgPicture.asset(
          ImagePath.iconCamera,
          width: AppDimensions.largeIconSize,
        ),
      ),
    );
  }
}
