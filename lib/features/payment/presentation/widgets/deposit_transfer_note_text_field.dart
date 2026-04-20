import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_text_field.dart';
import 'package:oneship_mobile/core/base/models/user_manager.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/payment/presentation/bloc/deposit_bloc.dart';

class DepositTransferNoteTextField extends StatefulWidget {
  const DepositTransferNoteTextField({super.key});

  @override
  State<DepositTransferNoteTextField> createState() =>
      _DepositTransferNoteTextFieldState();
}

class _DepositTransferNoteTextFieldState
    extends State<DepositTransferNoteTextField>
    with AutomaticKeepAliveClientMixin {
  final DepositBloc _depositBloc = getIt.get();
  final UserManager _userManager = getIt<UserManager>();
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    final userCode = _userManager.currentUser?.userCode ?? "";
    _controller.text = "KYQUY-$userCode";
    _depositBloc.transferNote = _controller.text;
  }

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
      enabled: false,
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
