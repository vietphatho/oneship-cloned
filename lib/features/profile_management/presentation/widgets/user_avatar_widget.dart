import 'package:flutter/cupertino.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';

class UserAvatarWidget extends StatelessWidget {
  const UserAvatarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final double avatarSize = AppDimensions.getScreenWidth() * 0.2;

    return Container(
      width: avatarSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.neutral8),
      ),
      // padding: const EdgeInsets.all(AppDimensions.padding),
      child: Icon(
        CupertinoIcons.person_solid,
        size: avatarSize,
        color: AppColors.neutral5,
      ),
    );
  }
}
