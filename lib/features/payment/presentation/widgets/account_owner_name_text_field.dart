import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/data/models/response/get_linked_payment_accounts_response.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_bloc.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_state.dart';

class AccountOwnerNameTextField extends StatefulWidget {
  const AccountOwnerNameTextField({super.key});

  @override
  State<AccountOwnerNameTextField> createState() =>
      _AccountOwnerNameTextFieldState();
}

class _AccountOwnerNameTextFieldState extends State<AccountOwnerNameTextField>
    with AutomaticKeepAliveClientMixin {
  final DepositBloc _depositBloc = getIt.get();

  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.text = _depositBloc.paymentMethod?.cardHolderName ?? "";
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocConsumer<DepositBloc, DepositState>(
      bloc: _depositBloc,
      listenWhen: (previous, current) => current is DepositDataChangedState,
      listener: (context, state) {
        if (state is DepositDataChangedState && state.data is PaymentAccount) {
          PaymentAccount account = state.data;
          _controller.text =
              account.accountName ?? account.cardHolderName ?? "";
        }
      },
      buildWhen: (previous, current) => current is DepositDataChangedState,
      builder: (context, state) {
        return CustomTextField(
          lableText: "bank_acc_owner_name".tr(),
          enabled: false,
          textEditingController: _controller,
        );
      },
    );
  }

  @override
  bool get wantKeepAlive => true;
}
