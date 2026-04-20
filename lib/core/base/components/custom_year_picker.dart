import 'dart:math';

import 'package:oneship_mobile/core/base/base_import_components.dart';
import 'package:oneship_mobile/core/base/components/custom_animated_pressable_widget.dart';
import 'package:oneship_mobile/core/base/components/custom_dialog.dart';
import 'package:oneship_mobile/core/themes/app_theme.dart';

class CustomYearPicker {
  static Future<DateTime?> show({
    required BuildContext context,
    int? initialYear,
    int firstYear = 1970,
    int lastYear = 2100,
  }) {
    return CustomDialog.showCustomDialog<DateTime?>(
      context,
      child: _CustomYearPickerView(
        initialYear: initialYear,
        firstYear: firstYear,
        lastYear: lastYear,
      ),
    );
  }
}

class _CustomYearPickerView extends StatefulWidget {
  const _CustomYearPickerView({
    this.initialYear,
    required this.firstYear,
    required this.lastYear,
  });

  final int? initialYear;
  final int firstYear;
  final int lastYear;

  @override
  State<_CustomYearPickerView> createState() => __CustomYearPickerViewState();
}

class __CustomYearPickerViewState extends State<_CustomYearPickerView> {
  late int _selectedYear;
  late final List<int> _years;
  final int _perPage = 15;
  late final int _pageCount;
  late final PageController _pageController;
  late int _currentPage;

  @override
  void initState() {
    super.initState();

    final nowYear = DateTime.now().year;
    _selectedYear = (widget.initialYear ?? nowYear).clamp(
      widget.firstYear,
      widget.lastYear,
    );

    _years = List<int>.generate(
      widget.lastYear - widget.firstYear + 1,
      (i) => widget.firstYear + i,
    );

    _pageCount = (_years.length / _perPage).ceil();

    final initialIndex = _years.indexOf(_selectedYear);
    final initialPage = (initialIndex >= 0) ? (initialIndex ~/ _perPage) : 0;
    _currentPage = initialPage;

    _pageController = PageController(initialPage: initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildYearTile(int year) {
    final bool isSelected = year == _selectedYear;
    final bool isCurrentYear = year == DateTime.now().year;

    return CustomAnimatedPressableWidget(
      onTap: () {
        // select and return immediately
        Navigator.of(context).pop(DateTime(year));
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.appColor
                  : AppColors.backgroundColor.withAlpha(120),
          borderRadius: BorderRadius.circular(8),
          border:
              isSelected
                  ? null
                  : Border.all(
                    color:
                        isCurrentYear
                            ? AppColors.appColor.valueOpacity(0.6)
                            : AppColors.neutral9,
                    width: isCurrentYear ? 1.5 : 1.0,
                  ),
        ),
        child: CustomText(
          text: year.toString(),
          textStyle:
              isSelected
                  ? AppTextStyles.titleSmall.copyWith(color: Colors.white)
                  : AppTextStyles.bodyMedium,
          color: isSelected ? Colors.white : AppColors.neutral3,
        ),
      ),
    );
  }

  Widget _buildPage(int pageIndex, BoxConstraints constraints) {
    final start = pageIndex * _perPage;
    final end = min(start + _perPage, _years.length);
    final pageYears = _years.sublist(start, end);

    return GridView.count(
      crossAxisCount: 3,
      childAspectRatio: constraints.maxWidth / (constraints.maxWidth * 0.5),
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: AppDimensions.xSmallSpacing,
      ),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      shrinkWrap: true,
      children: pageYears.map(_buildYearTile).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // header
        Row(
          children: [
            const Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.xSmallSpacing,
                ),
                child: CustomText(
                  text: 'Chọn năm',
                  textStyle: AppTextStyles.titleLarge,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).pop(null),
            ),
          ],
        ),
        AppSpacing.vertical(AppDimensions.smallSpacing),

        // pages
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 280, minHeight: 200),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return PageView.builder(
                controller: _pageController,
                itemCount: _pageCount,
                onPageChanged: (p) => setState(() => _currentPage = p),
                itemBuilder: (context, index) {
                  return _buildPage(index, constraints);
                },
              );
            },
          ),
        ),

        // pager + actions
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // jump to current year page button
              IconButton(
                tooltip: 'Current year',
                icon: const Icon(
                  Icons.calendar_today,
                  color: AppColors.neutral5,
                ),
                onPressed: () {
                  final now = DateTime.now().year;
                  if (now >= widget.firstYear && now <= widget.lastYear) {
                    final idx = _years.indexOf(now);
                    final page = idx ~/ _perPage;
                    _pageController.animateToPage(
                      page,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                    setState(() => _currentPage = page);
                  }
                },
              ),

              // cancel button
              TextButton(
                onPressed: () => Navigator.of(context).pop(null),
                child: CustomText(
                  text: 'Hủy',
                  textStyle: AppTextStyles.labelLarge,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
