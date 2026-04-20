import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/constants/constant.dart';
import 'package:oneship_mobile/core/extensions/currency_input_formatter.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_bloc.dart';

class DepositAmountToTransferTextField extends StatefulWidget {
  const DepositAmountToTransferTextField({super.key});

  @override
  State<DepositAmountToTransferTextField> createState() =>
      _DepositAmountToTransferTextFieldState();
}

class _DepositAmountToTransferTextFieldState
    extends State<DepositAmountToTransferTextField>
    with AutomaticKeepAliveClientMixin {
  final DepositBloc _depositBloc = getIt.get();
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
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
