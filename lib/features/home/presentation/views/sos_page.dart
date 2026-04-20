import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/sos_bloc.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/sos_state.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/sos_take_photo_button.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_bloc.dart';

class SosPage extends StatefulWidget {
  const SosPage({super.key});

  @override
  State<SosPage> createState() => _SosPageState();
}

class _SosPageState extends State<SosPage> {
  final SosBloc _sosBloc = getIt.get();
  final HomeBloc _homeBloc = getIt.get();

  @override
  void dispose() {
    _sosBloc.reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return BlocConsumer<SosBloc, SosState>(
      bloc: _sosBloc,
      listener: _handleListener,
      builder: (context, state) {
        return ScreenMain(
          appBarTitle: "SoS",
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
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: AppDimensions.smallSpacing,
                    crossAxisSpacing: AppDimensions.smallSpacing,
                  ),
                  itemCount: _sosBloc.images.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return const SosTakePhotoButton();
                    }

                    return _PhotoThumbnail(
                      image: _sosBloc.images[index - 1],
                      onRemove: _onRemove,
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppDimensions.mediumSpacing),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomButton.secondaryButton(
                        label: "call".tr(),
                        onPressed: _onCallSos,
                      ),
                    ),
                    AppSpacing.horizontal(AppDimensions.smallSpacing),
                    Expanded(
                      child: CustomButton.primaryButton(
                        label: "confirm".tr(),
                        onPressed: _sosBloc.submitTicket,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleListener(BuildContext context, SosState state) async {
    if (state is SosRaisedTicketState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showQuestionDialog(
            context,
            title: "success".tr(),
            message: "sos_raise_successfully".tr(),
            positiveButtonText: "call",
            onPositiveTapped: _onCallSos,
            onNegativeTapped: _onBack,
          );
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    } else if (state is SosErrorState) {
      CustomDialog.showErrorDialog(context, message: state.message.tr());
    }
  }

  void _onRemove(File image) {
    _sosBloc.removePhoto(image);
  }

  void _onCallSos() {
    final SplashBloc _splashBloc = getIt.get();
    var hotline = _splashBloc.state.systemConfig.data?.companyHotline;

    NativeService.openDialer(hotline ?? Constant.tpSwitchBoard);
  }

  void _onBack() {
    Navigator.pop(context);
    _homeBloc.changeOnlineStatus(false);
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
