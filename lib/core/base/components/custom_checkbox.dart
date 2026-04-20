import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomCheckbox extends StatefulWidget {
  final bool isChecked;
  final Function(bool?)? onCheckValue;
  const CustomCheckbox({super.key, this.isChecked = false, this.onCheckValue});

  @override
  State<CustomCheckbox> createState() => _CustomCheckboxState();
}

class _CustomCheckboxState extends State<CustomCheckbox> {
  Color getColor(Set<WidgetState> states) {
    const Set<WidgetState> interactiveStates = <WidgetState>{
      WidgetState.pressed,
      WidgetState.hovered,
      WidgetState.focused,
    };
    if (states.contains(WidgetState.focused)) {
      // Return the color when focused
      return Colors.blue;
    } else if (states.any(interactiveStates.contains)) {
      // Return the color when pressed or hovered
      return Colors.blue.valueOpacity(
        0.5,
      ); // Adjust opacity or use a different color
    }
    return widget.isChecked ? AppColors.appColor : Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20, // Set a fixed width for the Checkbox
      height: 20, // Set a fixed height for the Checkbox
      child: Checkbox(
        visualDensity: const VisualDensity(
          horizontal: -4, // Adjust as needed
          vertical: -4, // Adjust as needed
        ),
        side: BorderSide(
          width: 1,
          color: widget.isChecked ? AppColors.appColor : AppColors.grey300,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            4,
          ), // Adjust border radius as needed
        ),
        checkColor: Colors.white,
        fillColor: WidgetStateProperty.resolveWith(getColor),
        value: widget.isChecked,
        onChanged: widget.onCheckValue,
      ),
    );
  }
}
