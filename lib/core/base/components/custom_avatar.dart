import 'package:cached_network_image/cached_network_image.dart';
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

class _CustomAvatarState extends State<CustomAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final double delta = 3.0;
  final imgEndpoint = dotenv.env[Constant.imgEndpointKey];

  late double avatarSize;

  @override
  void initState() {
    super.initState();
    avatarSize = widget.size ?? AppDimensions.defaultAvatarRadius;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final UserModel user =
        getIt<UserManager>().currentUser ?? const UserModel();
    var colorScheme = AppTheme.getColorScheme(context);

    return Stack(
      alignment: Alignment.center,
      children: [
        RotationTransition(
          turns: _controller,
          child: Container(
            width: (avatarSize) + delta,
            height: (avatarSize) + delta,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.appColor, colorScheme.surface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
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
                      child: CachedNetworkImage(
                        imageUrl: "$imgEndpoint/${user.avatarUrl!}",
                        fit: BoxFit.cover,
                        errorWidget:
                            (context, url, error) => Icon(
                              CupertinoIcons.person_alt,
                              size: avatarSize,
                              color: AppColors.neutral5,
                            ),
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
