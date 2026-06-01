import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/package_assignment_state.dart';
import 'package:oneship_mobile/features/user/data/models/response/user_model.dart';

class CustomAvatar extends StatefulWidget {
  const CustomAvatar({super.key, this.size});

  final double? size;

  @override
  State<CustomAvatar> createState() => _CustomAvatarState();
}

class _CustomAvatarState extends State<CustomAvatar> {
  final double delta = 3.0;
  final imgEndpoint = dotenv.env[Constant.imgEndpointKey];
  final UserModel user = getIt<UserManager>().currentUser ?? const UserModel();

  late double avatarSize;

  @override
  void initState() {
    super.initState();
    avatarSize = widget.size ?? AppDimensions.defaultAvatarRadius;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          padding: const EdgeInsets.all(2.0),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.neutral8,
              borderRadius: BorderRadius.circular(avatarSize),
            ),
            child:
                user.avatarUrl == null
                    ? Icon(
                      CupertinoIcons.person_alt,
                      size: (avatarSize) * 0.7,
                      color: AppColors.neutral5,
                    )
                    : ClipRRect(
                      borderRadius: BorderRadius.circular(avatarSize),
                      // child: CachedNetworkImage(
                      //   imageUrl: "$imgEndpoint/${user.avatarUrl!}",
                      //   fit: BoxFit.cover,
                      //   memCacheWidth: 128,
                      //   memCacheHeight: 128,
                      //   progressIndicatorBuilder: (_, __, ___) {
                      //     return const SizedBox();
                      //   },
                      //   errorWidget: (context, url, error) {
                      //     return Icon(
                      //       CupertinoIcons.person_alt,
                      //       size: avatarSize,
                      //       color: AppColors.neutral5,
                      //     );
                      //   },
                      // ),
                      child: Image.network(
                        "$imgEndpoint/${user.avatarUrl!}",
                        height: 128,
                        width: 128,
                        errorBuilder: (context, url, error) {
                          return Icon(
                            CupertinoIcons.person_alt,
                            size: avatarSize,
                            color: AppColors.neutral5,
                          );
                        },
                      ),
                    ),
          ),
        ),
        Positioned(
          bottom: avatarSize * 0.06,
          right: avatarSize * 0.06,
          child: _ActiveStatusDot(size: avatarSize * 0.2),
        ),
      ],
    );
  }
}

class _ActiveStatusDot extends StatelessWidget {
  const _ActiveStatusDot({this.size});

  final double? size;

  @override
  Widget build(BuildContext context) {
    final PackageAssignmentBloc pkgAssignmentBloc = getIt.get();

    return BlocBuilder(
      bloc: pkgAssignmentBloc,
      buildWhen: (_, state) => state is PackageAsmtActiveStatusChangedState,
      builder: (context, state) {
        if (state is! PackageAsmtActiveStatusChangedState) {
          return const SizedBox();
        } else if (!state.isActive) {
          return const SizedBox();
        }
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          height: size ?? AppDimensions.xSmallIconSize,
          width: size ?? AppDimensions.xSmallIconSize,
          padding: AppDimensions.xxxSmallPaddingAll,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
