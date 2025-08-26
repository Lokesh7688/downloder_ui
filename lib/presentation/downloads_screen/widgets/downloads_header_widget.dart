import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DownloadsHeaderWidget extends StatelessWidget {
  final TextEditingController searchController;
  final bool isSelectionMode;
  final int selectedCount;
  final VoidCallback? onToggleSelectionMode;
  final VoidCallback? onClearSelection;
  final VoidCallback? onSelectAll;
  final VoidCallback? onShowSortOptions;
  final ValueChanged<String>? onSearchChanged;

  const DownloadsHeaderWidget({
    Key? key,
    required this.searchController,
    this.isSelectionMode = false,
    this.selectedCount = 0,
    this.onToggleSelectionMode,
    this.onClearSelection,
    this.onSelectAll,
    this.onShowSortOptions,
    this.onSearchChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(4.w, 2.h, 4.w, 1.h),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          if (isSelectionMode) ...[
            _buildSelectionModeHeader(context),
          ] else ...[
            _buildNormalHeader(context),
            SizedBox(height: 2.h),
            _buildSearchBar(context),
          ],
        ],
      ),
    );
  }

  Widget _buildNormalHeader(BuildContext context) {
    return Row(
      children: [
        Text(
          'Downloads',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onToggleSelectionMode,
          icon: CustomIconWidget(
            iconName: 'checklist',
            size: 24,
            color: Theme.of(context).iconTheme.color,
          ),
          tooltip: 'Select items',
        ),
        IconButton(
          onPressed: onShowSortOptions,
          icon: CustomIconWidget(
            iconName: 'sort',
            size: 24,
            color: Theme.of(context).iconTheme.color,
          ),
          tooltip: 'Sort options',
        ),
      ],
    );
  }

  Widget _buildSelectionModeHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onClearSelection,
          icon: CustomIconWidget(
            iconName: 'close',
            size: 24,
            color: Theme.of(context).iconTheme.color,
          ),
        ),
        SizedBox(width: 2.w),
        Text(
          '$selectedCount selected',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onSelectAll,
          child: Text(
            'Select All',
            style: TextStyle(
              color: AppTheme.lightTheme.colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
      ),
      child: TextField(
        controller: searchController,
        onChanged: onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Search downloads...',
          prefixIcon: Padding(
            padding: EdgeInsets.all(3.w),
            child: CustomIconWidget(
              iconName: 'search',
              size: 20,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
          suffixIcon: searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    searchController.clear();
                    onSearchChanged?.call('');
                  },
                  icon: CustomIconWidget(
                    iconName: 'clear',
                    size: 20,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 4.w,
            vertical: 2.h,
          ),
        ),
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}
