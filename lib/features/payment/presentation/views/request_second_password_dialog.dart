import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';

class RequestSecondPasswordDialog {
  static Future<String?> show(BuildContext context) {
    return CustomDialog.showCustomDialog<String?>(
      context,
      child: const _RequestSecondPasswordDialogView(),
    );
  }
}

class _RequestSecondPasswordDialogView extends StatefulWidget {
  const _RequestSecondPasswordDialogView();

  @override
  State<_RequestSecondPasswordDialogView> createState() =>
      _RequestSecondPasswordDialogViewState();
}

class _RequestSecondPasswordDialogViewState
    extends State<_RequestSecondPasswordDialogView> {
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
          text: "input_second_pw_mess".tr(args: ["withdrawal".tr()]),
          textAlign: TextAlign.center,
        ),
        AppSpacing.vertical(AppDimensions.mediumSpacing),
        CustomTextField(
          textEditingController: _controller,
          node: _node,
          obscureText: true,
          onFieldSubmitted: (value) {
            if (value.isEmpty) return;
            Navigator.pop(context, value);
          },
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
