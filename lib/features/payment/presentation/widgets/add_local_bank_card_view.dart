import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dropdown_menu.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/utils/validators.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/add_bank_account_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/payment_bloc.dart';

class AddLocalBankCardView extends StatelessWidget {
  AddLocalBankCardView({super.key});

  final AddBankAccountBloc _addBankAccountBloc = getIt.get();
  final PaymentBloc _paymentBloc = getIt.get();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomDropdownMenu(
          label: "account_bank_name".tr(),
          isRequired: true,
          menu:
              _paymentBloc.vietnamBanks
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
                              (context, error, stackTrace) => const Icon(
                                Icons.account_balance_rounded,
                                color: AppColors.neutral7,
                              ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
          onSelected: (value) {
            _addBankAccountBloc.bankName = value ?? "";
          },
        ),
        AppSpacing.vertical(AppDimensions.smallSpacing),
        CustomTextField(
          lableText: "account_owner_name".tr(),
          isRequired: true,
          hintText: "${"example".tr()}: Nguyen Van A",
          onChanged: (value) => _addBankAccountBloc.accountOwnerName = value,
          instruction: "acount_owner_name_hint_text".tr(),
          validator: Validators.validateFullName,
        ),
        // AppSpacing.vertical(AppDimensions.largeSpacing),
        //   CustomTextField(lableText: "bank_name".tr()),
        AppSpacing.vertical(AppDimensions.smallSpacing),
        CustomTextField(
          lableText: "id_card_num".tr(),
          isRequired: true,
          hintText: "${"example".tr()}: 0987654321",
          onChanged: (value) => _addBankAccountBloc.idCardNumber = value,
          validator: Validators.validateNationalId,
        ),
        AppSpacing.vertical(AppDimensions.smallSpacing),
        CustomTextField(
          lableText: "phone_number".tr(),
          hintText: "${"example".tr()}: 0123456789",
          onChanged: (value) => _addBankAccountBloc.phoneNumber = value,
          validator: Validators.validateOptionalPhoneNum,
        ),
        AppSpacing.vertical(AppDimensions.largeSpacing),
      ],
    );
  }
}
