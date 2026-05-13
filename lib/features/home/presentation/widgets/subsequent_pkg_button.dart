import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:oneship_mobile/features/delivery/presentation/bloc/delivery_state.dart';
import 'package:oneship_mobile/features/home/presentation/views/combine_order_dialog.dart';

class SubsequentPkgButton extends StatefulWidget {
  const SubsequentPkgButton({super.key});

  @override
  State<SubsequentPkgButton> createState() => _SubsequentPkgButtonState();
}

class _SubsequentPkgButtonState extends State<SubsequentPkgButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  final DeliveryBloc _deliveryBloc = getIt.get();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    // ..repeat(reverse: true);
    _animation = Tween<double>(
      begin: 0.92,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveryBloc, DeliveryState>(
      bloc: _deliveryBloc,
      buildWhen:
          (_, state) =>
              state is ViewDetailsCombineOrderState ||
              state is DeliveryContinueIncompletedPackageState,
      builder: (context, state) {
        // if (!_deliveryBloc.hasCombinePackage) return const SizedBox();

        return AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Transform.scale(scale: _animation.value, child: child);
          },
          child: InkWell(
            onTap: () {
              MergePkgsConfirmDialog.show(context);
            },
            child: Container(
              padding: AppDimensions.smallPaddingAll,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(100),
                boxShadow: const [
                  BoxShadow(color: AppColors.neutral6, blurRadius: 12),
                ],
              ),
              child: SvgPicture.asset(
                ImagePath.iconPickupTrunk,
                width: AppDimensions.largeIconSize,
              ),
            ),
          ),
        );
      },
    );
  }
}
