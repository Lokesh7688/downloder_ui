import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MediaPlayerControlsWidget extends StatelessWidget {
  final bool isPlaying;
  final bool isVideo;
  final Duration currentPosition;
  final Duration totalDuration;
  final VoidCallback onPlayPause;
  final Function(Duration) onSeek;
  final VoidCallback onFullscreen;
  final bool showControls;

  const MediaPlayerControlsWidget({
    Key? key,
    required this.isPlaying,
    required this.isVideo,
    required this.currentPosition,
    required this.totalDuration,
    required this.onPlayPause,
    required this.onSeek,
    required this.onFullscreen,
    required this.showControls,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: showControls ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.7),
              Colors.transparent,
              Colors.black.withValues(alpha: 0.7),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
          children: [
            _buildTopControls(context),
            const Spacer(),
            if (isVideo) _buildCenterControls(context),
            const Spacer(),
            if (isVideo) _buildBottomControls(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTopControls(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'arrow_back',
                  color: Colors.white,
                  size: 6.w,
                ),
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _showShareSheet(context),
              child: Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'share',
                  color: Colors.white,
                  size: 6.w,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCenterControls(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildControlButton(
          icon: 'replay_10',
          onTap: () => onSeek(Duration(
              seconds: (currentPosition.inSeconds - 10)
                  .clamp(0, totalDuration.inSeconds))),
        ),
        _buildControlButton(
          icon: isPlaying ? 'pause' : 'play_arrow',
          onTap: onPlayPause,
          size: 16.w,
        ),
        _buildControlButton(
          icon: 'forward_10',
          onTap: () => onSeek(Duration(
              seconds: (currentPosition.inSeconds + 10)
                  .clamp(0, totalDuration.inSeconds))),
        ),
      ],
    );
  }

  Widget _buildBottomControls(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                _formatDuration(currentPosition),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppTheme.primaryLight,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.3),
                    thumbColor: AppTheme.primaryLight,
                    overlayColor: AppTheme.primaryLight.withValues(alpha: 0.2),
                    trackHeight: 0.5.h,
                    thumbShape:
                        RoundSliderThumbShape(enabledThumbRadius: 1.5.w),
                  ),
                  child: Slider(
                    value: totalDuration.inMilliseconds > 0
                        ? currentPosition.inMilliseconds /
                            totalDuration.inMilliseconds
                        : 0.0,
                    onChanged: (value) {
                      final position = Duration(
                        milliseconds:
                            (value * totalDuration.inMilliseconds).round(),
                      );
                      onSeek(position);
                    },
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                _formatDuration(totalDuration),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
              ),
              SizedBox(width: 4.w),
              GestureDetector(
                onTap: onFullscreen,
                child: CustomIconWidget(
                  iconName: 'fullscreen',
                  color: Colors.white,
                  size: 6.w,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required String icon,
    required VoidCallback onTap,
    double? size,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
        ),
        child: CustomIconWidget(
          iconName: icon,
          color: Colors.white,
          size: size ?? 8.w,
        ),
      ),
    );
  }

  void _showShareSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(4.w)),
        ),
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2.w),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              'Share Content',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 3.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildShareOption(context, 'WhatsApp', 'share', Colors.green),
                _buildShareOption(context, 'Instagram', 'share', Colors.purple),
                _buildShareOption(context, 'Twitter', 'share', Colors.blue),
                _buildShareOption(context, 'More', 'more_horiz', Colors.grey),
              ],
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption(
      BuildContext context, String label, String icon, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        // Share functionality would be implemented here
      },
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: CustomIconWidget(
              iconName: icon,
              color: color,
              size: 6.w,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(seconds)}';
    }
  }
}
