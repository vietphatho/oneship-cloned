import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/add_bank_account_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/add_bank_account_state.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/widgets/add_local_bank_card_view.dart';

class AddPaymentAccountPage extends StatefulWidget {
  const AddPaymentAccountPage({super.key});

  @override
  State<AddPaymentAccountPage> createState() => _AddPaymentAccountPageState();
}

class _AddPaymentAccountPageState extends State<AddPaymentAccountPage> {
  final AddBankAccountBloc _addBankAccountBloc = getIt.get();
  final PaymentBloc _paymentBloc = getIt.get();
  final GlobalKey<FormState> _formKey = GlobalKey();

  @override
  void dispose() {
    getIt.resetLazySingleton<AddBankAccountBloc>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddBankAccountBloc, AddBankAccountState>(
      bloc: _addBankAccountBloc,
      listener: _handleListener,
      child: ScreenMain(
        appBarTitle: "add_bank_account".tr(),
        padding: AppDimensions.mediumPaddingHorizontal,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSpacing.vertical(AppDimensions.largeSpacing),
                CustomTextField(
                  lableText: "bank_acc_number".tr(),
                  isRequired: true,
                  hintText: "${"example".tr()}: 090123456789",
                  onChanged:
                      (value) => _addBankAccountBloc.accountNumber = value,
                  validator: Validators.validateBankAccountNumber,
                ),
                AppSpacing.vertical(AppDimensions.xSmallSpacing),
                // AddVisaCardView(),
                AddLocalBankCardView(),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.mediumRadius,
                    ),
                    color: AppColors.warningBackground1,
                  ),
                  padding: AppDimensions.mediumPaddingAll,
                  child: CustomText(text: "confidental_info_commitment".tr()),
                ),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                _SubmitButton(),
                AppSpacing.vertical(AppDimensions.largeSpacing),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, AddBankAccountState state) {
    if (state is AddBankAccountSubmitedState) {
      switch (state.resource.state) {
        case Result.loading:
          CustomDialog.showLoadingDialog(context);
          break;
        case Result.success:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showSuccessDialog(
            context,
            onClosed: () {
              Navigator.pop(context);
            },
          );
          _paymentBloc.fetchLinkedAccounts();
          break;
        case Result.error:
          CustomDialog.hideLoadingDialog(context);
          CustomDialog.showErrorDialog(
            context,
            message: state.resource.message,
          );
          break;
      }
    }
  }
}

class _SubmitButton extends StatelessWidget {
  _SubmitButton();

  final AddBankAccountBloc _addBankAccountBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddBankAccountBloc, AddBankAccountState>(
      bloc: _addBankAccountBloc,
      builder: (context, state) {
        return CustomButton.primaryButton(
          label: "continue".tr(),
          onPressed:
              _addBankAccountBloc.isEnableSubmit
                  ? () {
                    var formState = Form.of(context);
                    if (formState.validate()) {
                      _addBankAccountBloc.submit();
                    }
                  }
                  : null,
        );
      },
    );
  }
}
