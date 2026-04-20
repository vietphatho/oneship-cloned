import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/sos_bloc.dart';

class SosTakePhotoButton extends StatelessWidget {
  const SosTakePhotoButton({super.key});

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);
    final SosBloc _sosBloc = getIt.get();

    return CustomAnimatedPressableWidget(
      onTap: () async {
        final path = await Navigator.pushNamed<String?>(
          context,
          PathRoutes.cameraPage,
        );
        if (path != null) _sosBloc.takePhoto(path);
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
