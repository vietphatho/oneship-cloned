import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_switch_button.dart';
import 'package:oneship_mobile/features/profile_management/data/models/notification_setting_group.dart';

class NotificationSettingDetailItem extends StatefulWidget {
  const NotificationSettingDetailItem({super.key, required this.notiSettingDetail});

  final NotificationSettingDetail notiSettingDetail;

  @override
  State<NotificationSettingDetailItem> createState() =>
      _NotificationSettingDetailItemState();
}

class _NotificationSettingDetailItemState extends State<NotificationSettingDetailItem> {
  late bool isEnabled;

  @override
  void initState() {
    super.initState();
    isEnabled = true;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.xSmallSpacing),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: widget.notiSettingDetail.titleKey!.tr(),
                  textStyle: AppTextStyles.bodyMedium,
                  bold: true,
                ),
                AppSpacing.vertical(AppDimensions.xxSmallSpacing),
                CustomText(
                  text: widget.notiSettingDetail.descriptionKey!.tr(),
                  textStyle: AppTextStyles.bodyMedium,
                ),
              ],
            ),
          ),
          CustomSwitchButton(
            value: isEnabled,
            onChanged: (value) {
              setState(() {
                isEnabled = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
