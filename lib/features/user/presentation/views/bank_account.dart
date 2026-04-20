import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/custom_dropdown_menu.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/components/screen_main.dart';
import 'package:oneship_mobile/core/constants/result.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/auth/presentation/views/bank_data.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:oneship_mobile/features/user/data/models/request/request_bank_account.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_bloc.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_event.dart';
import 'package:oneship_mobile/features/user/presentation/bloc/user_document/user_document_state.dart';

class BankAccount extends StatefulWidget {
  const BankAccount({super.key});

  @override
  State<BankAccount> createState() => _BankAccountState();
}

class _BankAccountState extends State<BankAccount> {
  TextEditingController accountNameController = TextEditingController();
  TextEditingController accountNumberController = TextEditingController();
  TextEditingController bankNameController = TextEditingController();
  final UserDocumentBloc _userDocumentBloc = getIt.get();

  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    accountNameController.dispose();
    accountNumberController.dispose();
    bankNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: BlocListener<UserDocumentBloc, UserDocumentState>(
        bloc: _userDocumentBloc,
        listener: _handleListener,
        child: ScreenMain(
          padding: AppDimensions.mediumPaddingAll,
          appBarTitle: "bank_account".tr(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(text: "Bước 3", bold: true, size: TextSize.h2),
                AppSpacing.vertical(AppDimensions.mediumSpacing),
                CustomTextField(
                  isRequired: true,
                  paddingInput: AppDimensions.xSmallPaddingVertical,
                  textEditingController: accountNameController,
                  lableText: "account_holder_name".tr(),
                  hintText: "enter_account_holder_name".tr(),
                  validator: Validators.validateRequiredText,
                  textCapitalization: TextCapitalization.characters,
                ),
                CustomDropdownMenu(
                  label: "account_bank_name".tr(),
                  controller: bankNameController,
                  isRequired: true,
                  menu:
                      BankData.vietnamBanks
                          .map(
                            (e) => DropdownMenuEntry(
                              value: e.shortName,
                              label: e.shortName ?? "--",
                              leadingIcon: SizedBox(
                                width: 40,
                                height: 40,
                                child: Image.network(
                                  e.logoUrl ?? "",
                                  errorBuilder:
                                      (context, error, stackTrace) =>
                                          const Icon(
                                            Icons.account_balance_rounded,
                                            color: AppColors.neutral7,
                                          ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                  onSelected: (value) {
                    setState(() {});
                  },
                ),
                CustomTextField(
                  paddingInput: AppDimensions.xSmallPaddingVertical,
                  textEditingController: accountNumberController,
                  lableText: "account_number".tr(),
                  hintText: "enter_account_number".tr(),
                  keyboardType: TextInputType.number,
                  isRequired: true,
                  validator: Validators.validateBankAccountNumber,
                ),
                AppSpacing.vertical(AppDimensions.largeSpacing),
                CustomButton.primaryButton(
                  onPressed: () {
                    if (bankNameController.text.isEmpty) {
                      CustomDialog.showErrorDialog(context);
                      return;
                    }
                    if (_formKey.currentState!.validate()) {
                      RequestBankAccount request = RequestBankAccount(
                        bankName: bankNameController.text,
                        cardNumber: accountNumberController.text,
                        cardHolderName: accountNameController.text,
                      );
                      _userDocumentBloc.add(AddBankAccount(request));
                    }
                  },
                  label: "continue".tr(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleListener(BuildContext context, UserDocumentState state) {
    if (state is AddBankAccountState) {
      if (state.resource.state == Result.loading) {
        CustomDialog.showLoadingDialog(context);
      } else if (state.resource.state == Result.success) {
        final PaymentBloc paymentBloc = getIt.get();

        CustomDialog.hideLoadingDialog(context);
        paymentBloc.fetchLinkedAccounts();
        Navigator.pushNamed(context, PathRoutes.approvalProcessPage);
      } else {
        CustomDialog.hideLoadingDialog(context);
        CustomDialog.showErrorDialog(context, message: state.resource.message);
      }
    }
  }
}
