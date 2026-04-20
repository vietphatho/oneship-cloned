import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/routes/path_routes.dart';

class CustomQrScanningButton extends StatelessWidget {
  const CustomQrScanningButton({super.key, this.onQrScanned});

  final void Function(String scannedQr)? onQrScanned;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        Navigator.pushNamed<String>(
          context,
          PathRoutes.packageScanningPage,
        ).then((value) {
          if (value != null) onQrScanned?.call(value);
        });
      },
      icon: SvgPicture.asset(
        "assets/icons/ic_qr_scanning.svg",
        colorFilter: ColorFilter.mode(
          Theme.of(context).colorScheme.onSurface,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}
