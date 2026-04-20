import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_radio_button.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/enum_type.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_bloc.dart';
import 'package:oneship_mobile/features/splash/presentation/bloc/splash_state.dart';

class ThemeOptionsPage extends StatefulWidget {
  const ThemeOptionsPage({super.key});

  @override
  State<ThemeOptionsPage> createState() => _ThemeOptionsPageState();
}

class _ThemeOptionsPageState extends State<ThemeOptionsPage> {
  final SplashBloc _splashBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SplashBloc, SplashState>(
      bloc: _splashBloc,
      buildWhen: (_, state) => state is SplashThemeConfigChangedState,
      builder: (context, state) {
        return ScreenMain(
          appBarTitle: "theme".tr(),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.mediumSpacing,
            vertical: AppDimensions.largeSpacing,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomCard(
                padding: AppDimensions.mediumPaddingVertical,
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder:
                      (context, index) => _ThemeOptionItem(
                        mode: ThemeMode.values[index],
                        isSelected:
                            _splashBloc.themeMode == ThemeMode.values[index],
                        onTap: _onChanged,
                      ),
                  separatorBuilder:
                      (_, __) => const Divider(
                        indent: AppDimensions.smallSpacing,
                        endIndent: AppDimensions.smallSpacing,
                      ),
                  itemCount: ThemeMode.values.length,
                ),
              ),
              CustomText(
                text: "theme_instruction".tr(),
                textStyle: AppTextStyles.bodyLarge,
                color: AppColors.neutral6,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }

  void _onChanged(ThemeMode mode) {
    _splashBloc.changeThemeMode(mode);
  }
}

class _ThemeOptionItem extends StatelessWidget {
  const _ThemeOptionItem({
    required this.mode,
    this.onTap,
    required this.isSelected,
  });

  final ThemeMode mode;
  final bool isSelected;
  final void Function(ThemeMode mode)? onTap;

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return InkWell(
      onTap: () => onTap?.call(mode),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.xSmallSpacing,
          horizontal: AppDimensions.smallSpacing,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(mode.icon, color: colorScheme.onSurface),
                AppSpacing.horizontal(AppDimensions.smallSpacing),
                CustomText(
                  text: mode.name.tr(),
                  textStyle:
                      isSelected
                          ? AppTextStyles.titleLarge
                          : AppTextStyles.bodyLarge,
                  color: colorScheme.onSurface,
                ),
              ],
            ),
            CustomRadioButton(
              value: isSelected,
              onChanged: (value) {
                if (value) {
                  onTap?.call(mode);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
