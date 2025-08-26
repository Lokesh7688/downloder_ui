import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

enum SortOption {
  dateNewest,
  dateOldest,
  sizeLargest,
  sizeSmallest,
  typeVideos,
  typePosts,
  nameAZ,
  nameZA,
}

class SortOptionsWidget extends StatelessWidget {
  final SortOption currentSort;
  final ValueChanged<SortOption>? onSortChanged;

  const SortOptionsWidget({
    Key? key,
    required this.currentSort,
    this.onSortChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Row(
              children: [
                Text(
                  'Sort by',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Done',
                    style: TextStyle(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          _buildSortSection(
            context,
            'Date',
            [
              _SortOptionData(
                option: SortOption.dateNewest,
                title: 'Newest first',
                icon: 'arrow_downward',
              ),
              _SortOptionData(
                option: SortOption.dateOldest,
                title: 'Oldest first',
                icon: 'arrow_upward',
              ),
            ],
          ),
          _buildSortSection(
            context,
            'File Size',
            [
              _SortOptionData(
                option: SortOption.sizeLargest,
                title: 'Largest first',
                icon: 'trending_up',
              ),
              _SortOptionData(
                option: SortOption.sizeSmallest,
                title: 'Smallest first',
                icon: 'trending_down',
              ),
            ],
          ),
          _buildSortSection(
            context,
            'Content Type',
            [
              _SortOptionData(
                option: SortOption.typeVideos,
                title: 'Videos first',
                icon: 'play_circle_filled',
              ),
              _SortOptionData(
                option: SortOption.typePosts,
                title: 'Posts first',
                icon: 'image',
              ),
            ],
          ),
          _buildSortSection(
            context,
            'Name',
            [
              _SortOptionData(
                option: SortOption.nameAZ,
                title: 'A to Z',
                icon: 'sort_by_alpha',
              ),
              _SortOptionData(
                option: SortOption.nameZA,
                title: 'Z to A',
                icon: 'sort_by_alpha',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSortSection(
    BuildContext context,
    String title,
    List<_SortOptionData> options,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.h),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
          ),
        ),
        ...options.map((optionData) => _buildSortOption(context, optionData)),
        SizedBox(height: 1.h),
      ],
    );
  }

  Widget _buildSortOption(BuildContext context, _SortOptionData optionData) {
    final bool isSelected = currentSort == optionData.option;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSortChanged?.call(optionData.option),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
          child: Row(
            children: [
              CustomIconWidget(
                iconName: optionData.icon,
                size: 20,
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : Theme.of(context).iconTheme.color,
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  optionData.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: isSelected
                            ? AppTheme.lightTheme.colorScheme.primary
                            : Theme.of(context).textTheme.bodyLarge?.color,
                        fontWeight:
                            isSelected ? FontWeight.w500 : FontWeight.w400,
                      ),
                ),
              ),
              if (isSelected)
                CustomIconWidget(
                  iconName: 'check',
                  size: 20,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortOptionData {
  final SortOption option;
  final String title;
  final String icon;

  const _SortOptionData({
    required this.option,
    required this.title,
    required this.icon,
  });
}
