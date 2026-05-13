import 'dart:io';

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/base/components/signature_pad.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';

class ConfirmSignaturePage extends StatefulWidget {
  const ConfirmSignaturePage({super.key});

  @override
  State<ConfirmSignaturePage> createState() => _ConfirmSignaturePageState();
}

class _ConfirmSignaturePageState extends State<ConfirmSignaturePage> {
  final TextEditingController _nameController = TextEditingController();
  final SignatureController _signatureController = SignatureController(
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
    penStrokeWidth: 3,
  );

  final DeliveryBloc _deliveryBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _nameController.text = _deliveryBloc.currentOrder?.customerName ?? "";
  }

  void _onDrawEnd() async {
    if (_nameController.text.isEmpty) {
      CustomDialog.showErrorDialog(
        context,
        message: "please_enter_customer_name".tr(),
      );
      return;
    }

    if (_signatureController.isNotEmpty) {
      final pngBytes = await _signatureController.toPngBytes();
      final dir = Directory.systemTemp;
      File file = await File(
        "${dir.path}/signature_${DateTime.now().millisecondsSinceEpoch}.png",
      ).writeAsBytes(pngBytes!);
      _deliveryBloc.setSignaturePath(file.path);
      if (!mounted) return;
      Navigator.pushNamed(
        context,
        PathRoutes.confirmOrderPickup,
        arguments: _nameController.text,
      );
    } else {
      CustomDialog.showErrorDialog(
        context,
        message: "need_signature_of_customer_to_continue",
      );
    }
  }

  @override
  void dispose() {
    // _deliveryBloc.navigateToFirstOrder();
    _signatureController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenMain(
      padding: AppDimensions.mediumPaddingAll,
      appBarTitle: "customer_signature".tr(),
      child: SingleChildScrollView(
        child: Column(
          children: [
            CustomTextField(
              textEditingController: _nameController,
              lableText: "customer_name".tr(),
              isRequired: true,
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CustomText(text: "customer_signature".tr(), bold: true),
                    CustomText(
                      text: " *",
                      textStyle: AppTextStyles.labelLarge,
                      size: TextSize.text + 1,
                      color: AppColors.appColor,
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: () => _signatureController.clear(),
                  child: CustomText(
                    text: "clear".tr(),
                    color: AppColors.appColor,
                    bold: true,
                  ),
                ),
              ],
            ),
            AppSpacing.vertical(AppDimensions.smallSpacing),
            Container(
              width: AppDimensions.getScreenWidth(),
              height: AppDimensions.getScreenWidth() / 2,
              padding: AppDimensions.xxxSmallPaddingAll,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.grey200),
                borderRadius: AppDimensions.smallBorderRadius,
              ),
              child: Signature(
                controller: _signatureController,
                backgroundColor: Colors.white,
              ),
            ),
            AppSpacing.vertical(AppDimensions.mediumSpacing),
            CustomButton.primaryButton(
              label: "continue".tr(),
              onPressed: _onDrawEnd,
            ),
          ],
        ),
      ),
    );
  }
}
