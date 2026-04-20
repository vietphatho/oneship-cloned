import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/extensions/currency_input_formatter.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_bloc.dart';

class CodAmountToTransferTextField extends StatefulWidget {
  const CodAmountToTransferTextField({super.key});

  @override
  State<CodAmountToTransferTextField> createState() =>
      _CodAmountToTransferTextFieldState();
}

class _CodAmountToTransferTextFieldState
    extends State<CodAmountToTransferTextField> {
  final DepositBloc _depositBloc = getIt.get();
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    // var value = _paymentBloc.codAccount?.balance;
    // _controller.text = StringUtils.formatCurrency(value ?? 0);
    // _depositBloc.depositAmount = value ?? 0;
    if (_depositBloc.depositAmount > 0) {
      _controller.text = StringUtils.formatCurrency(_depositBloc.depositAmount);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      lableText: "money_to_transfer".tr(),
      textEditingController: _controller,
      inputFormatters: [CurrencyInputFormatter()],
      keyboardType: TextInputType.number,
      suffixText: Constant.currencyUnit,
      onChanged: (value) {
        _depositBloc.depositAmount =
            int.tryParse(value.replaceAll(',', '').replaceAll('.', '')) ?? 0;
      },
    );
  }
}
