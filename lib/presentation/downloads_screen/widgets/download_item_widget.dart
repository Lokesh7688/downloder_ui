import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DownloadItemWidget extends StatelessWidget {
  final Map<String, dynamic> downloadItem;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final ValueChanged<bool?>? onSelectionChanged;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;

  const DownloadItemWidget({
    Key? key,
    required this.downloadItem,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onTap,
    this.onLongPress,
    this.onSelectionChanged,
    this.onShare,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String contentType = downloadItem['contentType'] ?? 'post';
    final String title = downloadItem['title'] ?? 'Untitled';
    final String fileSize = downloadItem['fileSize'] ?? '0 MB';
    final String downloadDate = downloadItem['downloadDate'] ?? '';
    final String thumbnailUrl = downloadItem['thumbnailUrl'] ?? '';

    return Dismissible(
      key: Key(downloadItem['id'].toString()),
      background: _buildSwipeBackground(
        alignment: Alignment.centerLeft,
        color: AppTheme.lightTheme.colorScheme.primary,
        icon: 'share',
        label: 'Share',
      ),
      secondaryBackground: _buildSwipeBackground(
        alignment: Alignment.centerRight,
        color: AppTheme.lightTheme.colorScheme.error,
        icon: 'delete',
        label: 'Delete',
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onShare?.call();
          return false;
        } else if (direction == DismissDirection.endToStart) {
          return await _showDeleteConfirmation(context);
        }
        return false;
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          onDelete?.call();
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: EdgeInsets.all(3.w),
              child: Row(
                children: [
                  if (isSelectionMode) ...[
                    Checkbox(
                      value: isSelected,
                      onChanged: onSelectionChanged,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(width: 3.w),
                  ],
                  _buildThumbnail(thumbnailUrl, contentType),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            _buildContentTypeIcon(contentType),
                          ],
                        ),
                        SizedBox(height: 1.h),
                        Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'storage',
                              size: 16,
                              color:
                                  Theme.of(context).textTheme.bodySmall?.color,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              fileSize,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            SizedBox(width: 4.w),
                            CustomIconWidget(
                              iconName: 'access_time',
                              size: 16,
                              color:
                                  Theme.of(context).textTheme.bodySmall?.color,
                            ),
                            SizedBox(width: 1.w),
                            Expanded(
                              child: Text(
                                downloadDate,
                                style: Theme.of(context).textTheme.bodySmall,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(String thumbnailUrl, String contentType) {
    return Container(
      width: 15.w,
      height: 15.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: thumbnailUrl.isNotEmpty
            ? CustomImageWidget(
                imageUrl: thumbnailUrl,
                width: 15.w,
                height: 15.w,
                fit: BoxFit.cover,
              )
            : Center(
                child: CustomIconWidget(
                  iconName: _getContentTypeIcon(contentType),
                  size: 24,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
      ),
    );
  }

  Widget _buildContentTypeIcon(String contentType) {
    return Container(
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        color: _getContentTypeColor(contentType).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: CustomIconWidget(
        iconName: _getContentTypeIcon(contentType),
        size: 16,
        color: _getContentTypeColor(contentType),
      ),
    );
  }

  String _getContentTypeIcon(String contentType) {
    switch (contentType.toLowerCase()) {
      case 'reel':
      case 'video':
        return 'play_circle_filled';
      case 'story':
        return 'auto_stories';
      case 'igtv':
        return 'tv';
      case 'post':
      default:
        return 'image';
    }
  }

  Color _getContentTypeColor(String contentType) {
    switch (contentType.toLowerCase()) {
      case 'reel':
      case 'video':
        return const Color(0xFFE91E63);
      case 'story':
        return const Color(0xFF9C27B0);
      case 'igtv':
        return const Color(0xFF3F51B5);
      case 'post':
      default:
        return const Color(0xFF4CAF50);
    }
  }

  Widget _buildSwipeBackground({
    required Alignment alignment,
    required Color color,
    required String icon,
    required String label,
  }) {
    return Container(
      alignment: alignment,
      color: color,
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: icon,
            size: 24,
            color: Colors.white,
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Delete Download'),
              content: const Text(
                  'Are you sure you want to delete this download? This action cannot be undone.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.lightTheme.colorScheme.error,
                  ),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false;
  }
}
