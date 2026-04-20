import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/utils/function_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/home/presentation/bloc/home_bloc.dart';

class ExportLogsDialog {
  static Future<void> show(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(7, (i) => now.subtract(Duration(days: i)));

    return CustomDialog.showCustomDialog(
      context,
      child: Column(
        children: [
          CustomText(
            text: "export_logs".tr(),
            textStyle: AppTextStyles.titleLarge,
          ),
          ListView.separated(
            shrinkWrap: true,
            itemCount: days.length,
            itemBuilder: (context, index) {
              final date = days[index];
              final formatted = DateFormat(
                Constant.defaultDateFormat,
              ).format(date);
              return ListTile(
                title: CustomText(text: formatted),
                horizontalTitleGap: 0,
                onTap: () {
                  final HomeBloc _homeBloc = getIt.get();

                  FunctionUtils.delayOnTap(() async {
                    Navigator.pop(context, date);
                    await Future.delayed(Durations.medium4);
                    _homeBloc.exportLog(date);
                  });
                },
                visualDensity: VisualDensity.compact,
              );
            },
            separatorBuilder:
                (context, index) =>
                    const Divider(height: 0, color: AppColors.neutral7),
          ),
          CustomButton.secondaryButton(
            label: "close".tr(),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
