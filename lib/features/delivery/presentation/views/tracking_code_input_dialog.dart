import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/constants/constant.dart';

class TrackingCodeInputDialog {
  static Future<String?> show(BuildContext context) {
    return CustomDialog.showCustomDialog<String?>(
      context,
      child: const _TrackingCodeInputDialogView(),
    );
  }
}

class _TrackingCodeInputDialogView extends StatefulWidget {
  const _TrackingCodeInputDialogView();

  @override
  State<_TrackingCodeInputDialogView> createState() =>
      _TrackingCodeInputDialogViewState();
}

class _TrackingCodeInputDialogViewState
    extends State<_TrackingCodeInputDialogView> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _node = FocusNode();

  @override
  void initState() {
    super.initState();
    Future.delayed(Durations.short3).then((_) => _node.requestFocus());
  }

  @override
  void dispose() {
    if (mounted) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomText(
          text: "input_tracking_code".tr(),
          textAlign: TextAlign.center,
        ),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        CustomTextField(
          textEditingController: _controller,
          node: _node,
          hintText: "manual_input_hint".tr(
            args: ["${Constant.minOrderCodeCharacters}"],
          ),
          onFieldSubmitted: (value) {
            if (value.isEmpty) return;
            Navigator.pop(context, value);
          },
          // suffixIcon: CustomQrScanningButton(
          //   onQrScanned: (data) {
          //     Navigator.pop(context, data);
          //   },
          // ),
          textCapitalization: TextCapitalization.characters,
        ),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        Row(
          children: [
            Expanded(
              child: CustomButton.secondaryButton(
                label: "cancel".tr(),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
            AppSpacing.horizontal(AppDimensions.smallSpacing),
            Expanded(
              child: CustomButton.primaryButton(
                label: "confirm".tr(),
                onPressed: () {
                  Navigator.pop(context, _controller.text);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
