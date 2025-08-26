import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class ContentCaptionWidget extends StatelessWidget {
  final String caption;
  final List<String> hashtags;

  const ContentCaptionWidget({
    super.key,
    required this.caption,
    required this.hashtags,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: 20.h),
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (caption.isNotEmpty) _buildCaptionText(context),
          if (hashtags.isNotEmpty) ...[
            SizedBox(height: 1.h),
            _buildHashtagsSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildCaptionText(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _copyToClipboard(context, caption),
      child: Container(
        width: double.infinity,
        child: Text(
          caption,
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            height: 1.4,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
          maxLines: 6,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildHashtagsSection() {
    return Wrap(
      spacing: 2.w,
      runSpacing: 1.h,
      children: hashtags.map((hashtag) => _buildHashtagChip(hashtag)).toList(),
    );
  }

  Widget _buildHashtagChip(String hashtag) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        hashtag.startsWith('#') ? hashtag : '#$hashtag',
        style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
          color: AppTheme.lightTheme.primaryColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Caption copied to clipboard',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
          ),
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: AppTheme.lightTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
