import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ContentPreviewWidget extends StatelessWidget {
  final Map<String, dynamic> contentData;
  final VoidCallback? onPlayPressed;
  final VoidCallback? onFullScreenPressed;

  const ContentPreviewWidget({
    super.key,
    required this.contentData,
    this.onPlayPressed,
    this.onFullScreenPressed,
  });

  @override
  Widget build(BuildContext context) {
    final String contentType = (contentData['type'] as String?) ?? 'post';
    final String thumbnailUrl = (contentData['thumbnail'] as String?) ?? '';
    final List<dynamic> carouselImages =
        (contentData['carousel'] as List<dynamic>?) ?? [];
    final bool isVideo = contentType.toLowerCase() == 'reel' ||
        contentType.toLowerCase() == 'igtv';
    final bool isCarousel = carouselImages.isNotEmpty;

    return Container(
      width: double.infinity,
      height: 50.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: isCarousel
            ? _buildCarouselPreview()
            : _buildSingleContentPreview(isVideo, thumbnailUrl),
      ),
    );
  }

  Widget _buildSingleContentPreview(bool isVideo, String thumbnailUrl) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomImageWidget(
          imageUrl: thumbnailUrl,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
        ),
        if (isVideo) _buildVideoOverlay(),
        _buildFullScreenButton(),
      ],
    );
  }

  Widget _buildCarouselPreview() {
    final List<dynamic> carouselImages =
        (contentData['carousel'] as List<dynamic>?) ?? [];
    return PageView.builder(
      itemCount: carouselImages.length,
      itemBuilder: (context, index) {
        final imageUrl = (carouselImages[index] as String?) ?? '';
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomImageWidget(
              imageUrl: imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            ),
            _buildFullScreenButton(),
            _buildCarouselIndicator(index),
          ],
        );
      },
    );
  }

  Widget _buildVideoOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: Center(
        child: GestureDetector(
          onTap: onPlayPressed,
          child: Container(
            width: 15.w,
            height: 15.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: CustomIconWidget(
              iconName: 'play_arrow',
              color: AppTheme.lightTheme.primaryColor,
              size: 8.w,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFullScreenButton() {
    return Positioned(
      top: 2.h,
      right: 4.w,
      child: GestureDetector(
        onTap: onFullScreenPressed,
        child: Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: 'fullscreen',
            color: Colors.white,
            size: 5.w,
          ),
        ),
      ),
    );
  }

  Widget _buildCarouselIndicator(int currentIndex) {
    final List<dynamic> carouselImages =
        (contentData['carousel'] as List<dynamic>?) ?? [];

    return Positioned(
      bottom: 2.h,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          carouselImages.length,
          (index) => Container(
            margin: EdgeInsets.symmetric(horizontal: 1.w),
            width: index == currentIndex ? 3.w : 2.w,
            height: 1.h,
            decoration: BoxDecoration(
              color: index == currentIndex
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}