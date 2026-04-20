import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';

class CustomSwitchButton extends StatelessWidget {
  const CustomSwitchButton({super.key, required this.value, this.onChanged});

  final bool value;
  final void Function(bool)? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimensions.defaultHeightOfSwitch,
      child: FittedBox(
        fit: BoxFit.contain,
        child: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}
