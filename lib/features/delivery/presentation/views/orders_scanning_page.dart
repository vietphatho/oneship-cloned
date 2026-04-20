import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/base/components/liquid_glass_view.dart';
import 'package:oneship_mobile/core/base/views/qr_camera_view.dart';
import 'package:oneship_mobile/core/constants/channel_app.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';
import 'package:oneship_mobile/core/routes/route_observer_page.dart';
import 'package:oneship_mobile/core/services/native_service.dart';
import 'package:oneship_mobile/core/services/sound_effect.dart';
import 'package:oneship_mobile/core/utils/app_logger.dart';
import 'package:oneship_mobile/core/utils/image_path.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';
import 'package:oneship_mobile/di/injection_container.dart';
import 'package:oneship_mobile/features/delivery/data/models/response/get_orders_list_response.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_bloc.dart';
import 'package:oneship_mobile/features/order_management/presentation/bloc/order_scanning_state.dart';

class OrdersScanningPage extends StatefulWidget {
  const OrdersScanningPage({super.key, this.onScanned});

  final bool Function(String code)? onScanned;

  @override
  State<OrdersScanningPage> createState() => _OrdersScanningPageState();

  static const String callbackKey = "callback_key";
}

class _OrdersScanningPageState extends State<OrdersScanningPage>
    with TickerProviderStateMixin {
  final channel = const MethodChannel("channelCameraQR");
  final SoundEffect _audioManager = getIt.get<SoundEffect>();
  final OrderScanningBloc _orderScanningBloc = getIt.get();

  final GlobalKey _footerKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  AnimationController? _flyCtrl;
  Animation<Offset>? _flyOffset;
  Animation<double>? _flyScale;
  Animation<double>? _flyOpacity;
  bool _isScanning = true;
  @override
  void initState() {
    super.initState();
    channel.setMethodCallHandler((call) async {
      if (call.method == ChannelApp.onQRScannedMethod) {
        final code = call.arguments as String;
        AppLogger().log("QR code scanned: $code");

        if (!_isScanning) return;

        HapticFeedback.vibrate();
        if (widget.onScanned != null) {
          bool validCode = widget.onScanned?.call(code) ?? false;
          if (validCode) {
            _audioManager.playSuccessScanning();
            await _animateCodeToFooter(code);
          } else {
            _isScanning = false;
            _audioManager.playFailedScanning();
          }
        } else {
          Navigator.pop(context, code);
        }
      }
    });
  }

  @override
  void dispose() {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      NativeService.disposeCamera();
    }
    _flyCtrl?.dispose();
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener(
        bloc: _orderScanningBloc,
        listener: _handleListener,
        child: Stack(
          children: [
            const QrCameraView(),
            const Align(alignment: Alignment.topCenter, child: _AppBar()),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(key: _footerKey, child: const _Footer()),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _animateCodeToFooter(String code) async {
    // ensure we have context measurements
    await Future.delayed(const Duration(milliseconds: 30));
    if (!mounted) return;
    final media = MediaQuery.of(context);
    final start = Offset(media.size.width / 2, media.size.height * 0.45);

    // compute target center - fallback to bottom center if footer not ready
    Offset target = Offset(media.size.width / 2, media.size.height - 40);
    try {
      final box = _footerKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null) {
        final center = box.localToGlobal(box.size.center(Offset.zero));
        target = center;
      }
    } catch (_) {}

    // measure text to size container to content (ôm lấy nội dung)
    final textStyle = AppTextStyles.titleLarge;
    final tp = TextPainter(
      text: TextSpan(text: code, style: textStyle),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '...',
    );
    tp.layout(minWidth: 0, maxWidth: media.size.width * 0.9);
    final horizontalPadding = AppDimensions.smallSpacing;
    final verticalPadding = AppDimensions.smallSpacing;
    final containerWidth = tp.width + horizontalPadding * 2;
    final containerHeight = tp.height + verticalPadding * 2;

    _flyCtrl?.dispose();
    _flyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _flyOffset = Tween<Offset>(
      begin: start,
      end: target,
    ).animate(CurvedAnimation(parent: _flyCtrl!, curve: Curves.easeInCubic));
    _flyScale = Tween<double>(
      begin: 1.0,
      end: 0.2,
    ).animate(CurvedAnimation(parent: _flyCtrl!, curve: Curves.easeIn));
    _flyOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _flyCtrl!, curve: const Interval(0.6, 1.0)),
    );

    _overlayEntry = OverlayEntry(
      builder: (context) {
        return AnimatedBuilder(
          animation: _flyCtrl!,
          builder: (context, child) {
            final pos = _flyOffset!.value;
            final left = (pos.dx - containerWidth / 2).clamp(
              8.0,
              media.size.width - containerWidth - 8.0,
            );
            final top = (pos.dy - containerHeight / 2).clamp(
              8.0,
              media.size.height - containerHeight - 8.0,
            );

            return Positioned(
              left: left,
              top: top,
              child: Opacity(
                opacity: _flyOpacity!.value,
                child: Transform.scale(
                  scale: _flyScale!.value,
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: AppDimensions.largeBorderRadius,
                    child: LiquidGlassView(
                      borderRadius: AppDimensions.largeBorderRadius,
                      blurness: 8,
                      opacity: 0.3,
                      child: Container(
                        width: containerWidth,
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: verticalPadding,
                        ),
                        child: Column(
                          children: [
                            SvgPicture.asset(ImagePath.iconPackageOrder),
                            // CustomText(
                            //   text: code,
                            //   maxLine: 1,
                            //   overflow: TextOverflow.ellipsis,
                            //   textStyle: textStyle,
                            //   onLiquidGlass: true,
                            // ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
    await _flyCtrl!.forward();
    _overlayEntry?.remove();
    _overlayEntry = null;
    _flyCtrl?.dispose();
    _flyCtrl = null;
  }

  void _handleListener(BuildContext context, OrderScanningState state) {
    if (state is OrderScanningErrorState &&
        RouteObserverPage.currentRoute == PathRoutes.ordersScanningPage) {
      CustomDialog.showErrorDialog(
        context,
        message: state.message,
        onClosed: () {
          _isScanning = true;
        },
      );
    } else if (state is OrderScanningValidateExistedState) {
      if (_orderScanningBloc.validateQty()) {
        Navigator.pop(context);
      }
    }
  }
}

class _AppBar extends StatelessWidget {
  const _AppBar();

  @override
  Widget build(BuildContext context) {
    final OrderScanningBloc _orderScanningBloc = getIt.get();

    return LiquidGlassView(
      blurness: 8,
      opacity: 0.3,
      child: SafeArea(
        bottom: false,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.smallSpacing,
            vertical: AppDimensions.smallSpacing,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.neutral2,
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      text: "qr_scanning".tr(),
                      textStyle: AppTextStyles.appBarTitle,
                      color: AppColors.neutral2,
                      textAlign: TextAlign.center,
                      onLiquidGlass: true,
                    ),
                    BlocBuilder(
                      bloc: _orderScanningBloc,
                      builder: (context, state) {
                        return CustomText(
                          text:
                              "${"scanned".tr()}: "
                              "${_orderScanningBloc.checkedOrdPkgCount}/${_orderScanningBloc.orders.length}",
                          textStyle: AppTextStyles.bodyMedium,
                          color: AppColors.neutral2,
                          textAlign: TextAlign.center,
                          onLiquidGlass: true,
                        );
                      },
                    ),
                  ],
                ),
              ),
              Opacity(
                opacity: 0.0,
                child: IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.neutral2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final OrderScanningBloc _orderScanningBloc = getIt.get();

    return BlocBuilder(
      bloc: _orderScanningBloc,
      buildWhen: (_, state) => state is OrderScanningValidateExistedState,
      builder: (context, state) {
        OrderModel? orderModel;
        if (state is OrderScanningValidateExistedState) {
          orderModel = state.order;
        }

        return LiquidGlassView(
          blurness: 8,
          opacity: 0.3,
          child: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.mediumSpacing,
                vertical: AppDimensions.smallSpacing,
              ),
              width: double.maxFinite,
              child:
                  (orderModel != null)
                      ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(
                                ImagePath.iconPackageOrder,
                                width: AppDimensions.mediumIconSize * 2,
                              ),
                              AppSpacing.horizontal(AppDimensions.smallSpacing),
                              Expanded(
                                child: CustomText(
                                  text: orderModel.trackingCode,
                                  textStyle: AppTextStyles.titleLarge,
                                  onLiquidGlass: true,
                                ),
                              ),
                            ],
                          ),
                          AppSpacing.vertical(AppDimensions.mediumSpacing),
                          _buildInfoField(
                            icon: Icons.person,
                            value: orderModel.customerName,
                          ),
                          _buildInfoField(
                            icon: Icons.location_on_rounded,
                            value: orderModel.fullAddress,
                          ),
                          _buildInfoField(
                            icon: Icons.attach_money_rounded,
                            value: StringUtils.formatCurrency(
                              orderModel.collectAmount ?? 0,
                              withUnit: true,
                            ),
                          ),
                        ],
                      )
                      : const SizedBox(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoField({required IconData icon, required String? value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.xxxSmallSpacing,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: AppDimensions.mediumIconSize,
            color: AppColors.accentColor1,
            shadows: const [
              Shadow(color: AppColors.neutral9, blurRadius: 24),
              Shadow(color: Colors.white, blurRadius: 24),
            ],
          ),
          AppSpacing.horizontal(AppDimensions.xSmallSpacing),
          Expanded(
            child: CustomText(
              text: value,
              textStyle: AppTextStyles.bodyLarge,
              fontWeight: FontWeight.w500,
              onLiquidGlass: true,
            ),
          ),
        ],
      ),
    );
  }

  // void _handleListener(BuildContext context, DeliveryState state) {
  //   final DeliveryBloc deliveryBloc = getIt.get();
  //   if (deliveryBloc.canConfirmFullQty) {
  //     deliveryBloc.confirmOrderQuantity();
  //     Future.delayed(const Duration(seconds: 2)).then((_) {
  //       if (!context.mounted) return;
  //       // Navigator.pushReplacementNamed(context, PathRoutes.confirmOrderPickup);
  //       Navigator.pop(context);
  //     });
  //   }
  // }
}
