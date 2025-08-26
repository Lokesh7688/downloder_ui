import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ContentMetadataWidget extends StatelessWidget {
  final Map<String, dynamic> metadata;

  const ContentMetadataWidget({
    super.key,
    required this.metadata,
  });

  @override
  Widget build(BuildContext context) {
    final String username = (metadata['username'] as String?) ?? 'Unknown User';
    final String postDate = (metadata['postDate'] as String?) ?? 'Unknown Date';
    final String viewCount = (metadata['viewCount'] as String?) ?? '0';
    final String profileImage = (metadata['profileImage'] as String?) ?? '';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildProfileImage(profileImage),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildUsername(username),
                SizedBox(height: 0.5.h),
                _buildPostInfo(postDate, viewCount),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage(String profileImage) {
    return Container(
      width: 12.w,
      height: 12.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: ClipOval(
        child: profileImage.isNotEmpty
            ? CustomImageWidget(
                imageUrl: profileImage,
                width: 12.w,
                height: 12.w,
                fit: BoxFit.cover,
              )
            : Container(
                color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                child: CustomIconWidget(
                  iconName: 'person',
                  color: AppTheme.lightTheme.primaryColor,
                  size: 6.w,
                ),
              ),
      ),
    );
  }

  Widget _buildUsername(String username) {
    return Text(
      '@$username',
      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppTheme.lightTheme.colorScheme.onSurface,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPostInfo(String postDate, String viewCount) {
    return Row(
      children: [
        CustomIconWidget(
          iconName: 'schedule',
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 3.w,
        ),
        SizedBox(width: 1.w),
        Text(
          postDate,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(width: 4.w),
        CustomIconWidget(
          iconName: 'visibility',
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 3.w,
        ),
        SizedBox(width: 1.w),
        Text(
          '$viewCount views',
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
