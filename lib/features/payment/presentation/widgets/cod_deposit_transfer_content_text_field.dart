import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_bloc.dart';

class CodDepositTransferContentTextField extends StatefulWidget {
  const CodDepositTransferContentTextField({super.key});

  @override
  State<CodDepositTransferContentTextField> createState() =>
      _CodDepositTransferContentTextFieldState();
}

class _CodDepositTransferContentTextFieldState
    extends State<CodDepositTransferContentTextField> {
  final DepositBloc _depositBloc = getIt.get();
  final UserManager _userManager = getIt<UserManager>();
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    final userCode = _userManager.currentUser?.userCode ?? "";
    _controller.text = "COD-$userCode";
    _depositBloc.transferNote = _controller.text;
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    _depositBloc.transferNote = "";
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      lableText: "content".tr(),
      textEditingController: _controller,
      maxLine: 3,
      // suffixIcon: const CustomTextFieldCopyButton(),
      onChanged: (value) {
        _depositBloc.transferNote = value;
      },
    );
  }
}
