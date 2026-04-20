import 'package:flutter/material.dart';
import 'package:oneship_mobile/core/base/components/app_spacing.dart';
import 'package:oneship_mobile/core/base/components/custom_text.dart';
import 'package:oneship_mobile/core/size/text_size.dart';
import 'package:oneship_mobile/core/themes/app_colors.dart';
import 'package:oneship_mobile/core/themes/app_dimensions.dart';
import 'package:oneship_mobile/core/themes/app_text_style.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';
import 'package:oneship_mobile/core/utils/string_utils.dart';

class CustomDropdownMenu<T> extends StatefulWidget {
  final List<DropdownMenuEntry<T>> menu;
  final T? initialValue;
  final ValueChanged<T?>? onSelected;
  final TextEditingController? controller;
  final String hintText;
  final String label;
  final bool isRequired;
  final FormFieldValidator<T>? validator;
  final double paddingMenu;
  final bool enableSearch;

  const CustomDropdownMenu({
    super.key,
    this.controller,
    this.menu = const [],
    this.initialValue,
    this.onSelected,
    this.validator,
    this.hintText = "",
    this.label = "",
    this.isRequired = false,
    this.paddingMenu = AppDimensions.mediumSpacing * 2,
    this.enableSearch = true,
  });

  @override
  State<CustomDropdownMenu<T>> createState() => _CustomDropdownMenuState<T>();
}

class _CustomDropdownMenuState<T> extends State<CustomDropdownMenu<T>> {
  late TextEditingController _controller;
  List<DropdownMenuEntry<T>> _filteredMenu = [];

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _filteredMenu = widget.menu;
    _controller.addListener(_onSearchChanged);
  }

  @override
  void didUpdateWidget(covariant CustomDropdownMenu<T> oldWidget) {
    if (oldWidget.menu != widget.menu) {
      _filteredMenu = widget.menu;
    }
    super.didUpdateWidget(oldWidget);
  }

  void _onSearchChanged() {
    setState(() {
      final query = StringUtils.normalize(_controller.text);
      _filteredMenu =
          (widget.menu).where((entry) {
            final label = StringUtils.normalize(entry.label);
            return label.contains(query);
          }).toList();
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var colorScheme = AppTheme.getColorScheme(context);

    return FormField<T>(
      initialValue: widget.initialValue,
      validator: widget.validator,
      builder: (FormFieldState<T> state) {
        final hasError = state.hasError;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
            if (widget.label.isNotEmpty)
              Row(
                children: [
                  CustomText(
                    text: widget.label,
                    textStyle: AppTextStyles.labelLarge,
                    color:
                        hasError ? AppColors.appColor : colorScheme.onSurface,
                  ),
                  if (widget.isRequired)
                    const CustomText(text: " *", color: AppColors.appColor),
                ],
              ),
            const SizedBox(height: 8),
            DropdownMenu<T>(
              requestFocusOnTap: widget.enableSearch,
              controller: _controller,
              menuHeight: 200,
              enableFilter: false,
              hintText: widget.hintText,
              trailingIcon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.neutral6,
              ),
              selectedTrailingIcon: const Icon(
                Icons.keyboard_arrow_up,
                color: AppColors.neutral6,
              ),
              textStyle: AppTextStyles.defaultTextStyle,
              inputDecorationTheme: InputDecorationTheme(
                hintStyle: TextStyle(
                  fontSize: TextSize.p + 1,
                  fontFamily: AppTextStyles.fontFamily,
                  fontWeight: FontWeight.w300,
                  color: Colors.grey.shade500,
                ),
                contentPadding: AppDimensions.mediumPaddingAll,
                filled: true,
                fillColor: colorScheme.surfaceContainerHigh,
                border: _getBorder(colorScheme),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: hasError ? AppColors.appColor : colorScheme.surface,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: _getBorder(colorScheme),
                errorBorder: _getBorder(colorScheme),
                focusedErrorBorder: _getBorder(colorScheme),
              ),
              width: AppDimensions.getScreenWidth() - widget.paddingMenu,
              onSelected: (value) {
                state.didChange(value);
                state.validate();
                widget.onSelected?.call(value);
              },
              menuStyle: MenuStyle(
                padding: WidgetStateProperty.all(const EdgeInsets.only(top: 8)),
                elevation: WidgetStateProperty.all(4),
                backgroundColor: WidgetStateProperty.all(
                  colorScheme.surfaceContainerHigh,
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              dropdownMenuEntries:
                  widget.enableSearch ? _filteredMenu : widget.menu,
            ),

            if (hasError)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: CustomText(
                  text: state.errorText!,
                  color: AppColors.appColor,
                  size: TextSize.text,
                ),
              ),
            AppSpacing.vertical(AppDimensions.xSmallSpacing),
          ],
        );
      },
    );
  }

  OutlineInputBorder _getBorder(ColorScheme colorScheme) => OutlineInputBorder(
    borderSide: BorderSide(color: colorScheme.outline),
    borderRadius: BorderRadius.circular(8),
  );
}
