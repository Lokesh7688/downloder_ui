import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class StorageUsageWidget extends StatelessWidget {
  final double usedSpace;
  final double totalSpace;
  final Map<String, double> contentTypeBreakdown;

  const StorageUsageWidget({
    Key? key,
    required this.usedSpace,
    required this.totalSpace,
    required this.contentTypeBreakdown,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double usagePercentage = (usedSpace / totalSpace) * 100;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'storage',
                size: 20,
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
              SizedBox(width: 2.w),
              Text(
                'Storage Usage',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              Text(
                '${_formatSize(usedSpace)} / ${_formatSize(totalSpace)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _buildProgressBar(usagePercentage),
          SizedBox(height: 2.h),
          _buildContentTypeBreakdown(context),
        ],
      ),
    );
  }

  Widget _buildProgressBar(double percentage) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${percentage.toStringAsFixed(1)}% used',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: _getUsageColor(percentage),
              ),
            ),
            Text(
              '${(100 - percentage).toStringAsFixed(1)}% free',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Colors.grey[300],
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage / 100,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [
                    _getUsageColor(percentage),
                    _getUsageColor(percentage).withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentTypeBreakdown(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Breakdown by Content Type',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        SizedBox(height: 1.h),
        ...contentTypeBreakdown.entries.map((entry) {
          return _buildBreakdownItem(
            context,
            entry.key,
            entry.value,
            _getContentTypeColor(entry.key),
            _getContentTypeIcon(entry.key),
          );
        }).toList(),
      ],
    );
  }

  Widget _buildBreakdownItem(
    BuildContext context,
    String contentType,
    double size,
    Color color,
    String iconName,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 2.w),
          CustomIconWidget(
            iconName: iconName,
            size: 16,
            color: color,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              contentType.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Text(
            _formatSize(size),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Color _getUsageColor(double percentage) {
    if (percentage >= 90) {
      return const Color(0xFFE53E3E);
    } else if (percentage >= 70) {
      return const Color(0xFFFF8C00);
    } else {
      return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  Color _getContentTypeColor(String contentType) {
    switch (contentType.toLowerCase()) {
      case 'reels':
        return const Color(0xFFE91E63);
      case 'stories':
        return const Color(0xFF9C27B0);
      case 'igtv':
        return const Color(0xFF3F51B5);
      case 'posts':
      default:
        return const Color(0xFF4CAF50);
    }
  }

  String _getContentTypeIcon(String contentType) {
    switch (contentType.toLowerCase()) {
      case 'reels':
        return 'play_circle_filled';
      case 'stories':
        return 'auto_stories';
      case 'igtv':
        return 'tv';
      case 'posts':
      default:
        return 'image';
    }
  }

  String _formatSize(double bytes) {
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    } else if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${bytes.toStringAsFixed(0)} B';
    }
  }
}
