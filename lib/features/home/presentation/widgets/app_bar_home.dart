import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_avatar.dart';
import 'package:oneship_mobile/core/base/components/liquid_glass_view.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/average_rating_widget.dart';
import 'package:oneship_mobile/features/home/presentation/widgets/sos_button.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user/user_state.dart';

class AppBarHome extends StatelessWidget {
  const AppBarHome({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      buildWhen: (_, state) => state is GetUserInfoState,
      bloc: getIt<UserBloc>(),
      builder: (context, state) {
        UserManager userManager = getIt<UserManager>();
        UserModel user = userManager.currentUser ?? const UserModel();

        return LiquidGlassView(
          blurness: 6,
          child: SafeArea(
            bottom: false,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.mediumSpacing,
                vertical: AppDimensions.smallSpacing,
              ),
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: Scaffold.of(context).openDrawer,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const CustomAvatar(),
                          AppSpacing.horizontal(AppDimensions.xSmallSpacing),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomText(
                                text:
                                    "${"hello".tr()} ${FunctionUtils.formatLastName(user.userNicename) ?? user.userLogin}",
                                bold: true,
                              ),
                              AverageRatingWidget(
                                averageRating:
                                    userManager.ratingDetail?.avgRating,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppSpacing.horizontal(AppDimensions.mediumSpacing),
                  const SOSButton(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
