import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/content_caption_widget.dart';
import './widgets/content_metadata_widget.dart';
import './widgets/content_preview_widget.dart';
import './widgets/content_type_badge_widget.dart';
import './widgets/download_options_widget.dart';
import './widgets/download_progress_widget.dart';

class ContentPreviewScreen extends StatefulWidget {
  const ContentPreviewScreen({super.key});

  @override
  State<ContentPreviewScreen> createState() => _ContentPreviewScreenState();
}

class _ContentPreviewScreenState extends State<ContentPreviewScreen>
    with TickerProviderStateMixin {
  bool isDownloading = false;
  double downloadProgress = 0.0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Mock Instagram content data
  final Map<String, dynamic> mockContentData = {
    "id": "instagram_reel_001",
    "type": "Reel",
    "thumbnail":
        "https://images.pexels.com/photos/3184291/pexels-photo-3184291.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
    "videoUrl":
        "https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4",
    "caption":
        "Amazing sunset vibes at the beach! Nothing beats the golden hour magic. Perfect end to a beautiful day. 🌅✨",
    "hashtags": [
      "sunset",
      "beach",
      "goldenhour",
      "vibes",
      "nature",
      "photography",
      "beautiful",
      "magic"
    ],
    "metadata": {
      "username": "travel_explorer_23",
      "postDate": "2 hours ago",
      "viewCount": "12.5K",
      "profileImage":
          "https://images.pexels.com/photos/1239291/pexels-photo-1239291.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1"
    },
    "carousel": []
  };

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 2.h),
                      ContentPreviewWidget(
                        contentData: mockContentData,
                        onPlayPressed: _handlePlayPressed,
                        onFullScreenPressed: _handleFullScreenPressed,
                      ),
                      SizedBox(height: 2.h),
                      ContentCaptionWidget(
                        caption: (mockContentData['caption'] as String?) ?? '',
                        hashtags:
                            ((mockContentData['hashtags'] as List<dynamic>?) ??
                                    [])
                                .map((tag) => tag.toString())
                                .toList(),
                      ),
                      SizedBox(height: 1.h),
                      ContentMetadataWidget(
                        metadata: (mockContentData['metadata']
                                as Map<String, dynamic>?) ??
                            {},
                      ),
                      SizedBox(height: 2.h),
                      DownloadProgressWidget(
                        progress: downloadProgress,
                        isDownloading: isDownloading,
                        onCancel: _handleCancelDownload,
                      ),
                      if (!isDownloading)
                        DownloadOptionsWidget(
                          onDownloadPressed: _handleDownloadPressed,
                          onPreviewPressed: _handlePreviewPressed,
                        ),
                      SizedBox(height: 4.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final String contentType = (mockContentData['type'] as String?) ?? 'Post';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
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
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.outline
                      .withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: CustomIconWidget(
                iconName: 'arrow_back',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 6.w,
              ),
            ),
          ),
          SizedBox(width: 4.w),
          ContentTypeBadgeWidget(contentType: contentType),
          const Spacer(),
          GestureDetector(
            onTap: _handleSharePressed,
            child: Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color:
                      AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: CustomIconWidget(
                iconName: 'share',
                color: AppTheme.lightTheme.primaryColor,
                size: 5.w,
              ),
            ),
          ),
          SizedBox(width: 2.w),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppTheme.errorColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: CustomIconWidget(
                iconName: 'close',
                color: AppTheme.errorColor,
                size: 5.w,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handlePlayPressed() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(context, '/built-in-media-player-screen');
  }

  void _handleFullScreenPressed() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(context, '/built-in-media-player-screen');
  }

  void _handleSharePressed() {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Share functionality will be available soon',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.lightTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleDownloadPressed(String quality, String format) {
    if (isDownloading) return;

    HapticFeedback.mediumImpact();
    setState(() {
      isDownloading = true;
      downloadProgress = 0.0;
    });

    // Simulate download progress
    _simulateDownload();
  }

  void _handlePreviewPressed() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(context, '/built-in-media-player-screen');
  }

  void _handleCancelDownload() {
    HapticFeedback.lightImpact();
    setState(() {
      isDownloading = false;
      downloadProgress = 0.0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Download cancelled',
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.white,
          ),
        ),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _simulateDownload() {
    const int totalSteps = 100;
    int currentStep = 0;

    void updateProgress() {
      if (!isDownloading) return;

      currentStep += 2;
      setState(() {
        downloadProgress = currentStep / totalSteps;
      });

      if (currentStep >= totalSteps) {
        _completeDownload();
      } else {
        Future.delayed(const Duration(milliseconds: 100), updateProgress);
      }
    }

    updateProgress();
  }

  void _completeDownload() {
    HapticFeedback.heavyImpact();
    setState(() {
      isDownloading = false;
      downloadProgress = 0.0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: Colors.white,
              size: 5.w,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                'Content downloaded successfully to gallery!',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'View',
          textColor: Colors.white,
          onPressed: () {
            Navigator.pushNamed(context, '/downloads-screen');
          },
        ),
      ),
    );

    // Navigate back to home screen after a short delay
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home-screen',
          (route) => false,
        );
      }
    });
  }
}
