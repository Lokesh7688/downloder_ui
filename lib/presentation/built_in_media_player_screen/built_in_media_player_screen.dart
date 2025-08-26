import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/content_details_sheet_widget.dart';
import './widgets/image_viewer_widget.dart';
import './widgets/media_player_controls_widget.dart';

class BuiltInMediaPlayerScreen extends StatefulWidget {
  const BuiltInMediaPlayerScreen({Key? key}) : super(key: key);

  @override
  State<BuiltInMediaPlayerScreen> createState() =>
      _BuiltInMediaPlayerScreenState();
}

class _BuiltInMediaPlayerScreenState extends State<BuiltInMediaPlayerScreen>
    with TickerProviderStateMixin {
  // Mock video player state
  bool _isPlaying = false;
  bool _showControls = true;
  Duration _currentPosition = const Duration(seconds: 15);
  Duration _totalDuration = const Duration(seconds: 45);
  bool _isFullscreen = false;

  // Content data
  late Map<String, dynamic> _contentData;
  bool _isVideo = true;

  @override
  void initState() {
    super.initState();
    _initializeContent();
    _hideControlsAfterDelay();

    // Hide status bar for immersive experience
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    // Restore status bar
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _initializeContent() {
    // Mock content data - in real app this would come from navigation arguments
    _contentData = {
      'id': '1',
      'type': 'video',
      'title': 'Amazing Instagram Reel',
      'caption':
          'Check out this incredible sunset view from the mountains! The colors are absolutely breathtaking and the peaceful atmosphere makes it perfect for meditation and relaxation. Nature never fails to amaze us with its beauty. 🌅✨ #sunset #mountains #nature #peaceful #meditation #breathtaking #colors #beauty #amazing #instagram',
      'hashtags': [
        '#sunset',
        '#mountains',
        '#nature',
        '#peaceful',
        '#meditation',
        '#breathtaking'
      ],
      'downloadDate': 'Aug 25, 2025',
      'size': '15.2 MB',
      'quality': 'HD 1080p',
      'duration': '0:45',
      'videoUrl':
          'https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4',
      'thumbnailUrl':
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=600&fit=crop',
      'imageUrls': [
        'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=600&fit=crop',
        'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400&h=600&fit=crop',
        'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400&h=600&fit=crop',
      ],
    };

    _isVideo = _contentData['type'] == 'video';
  }

  void _hideControlsAfterDelay() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isPlaying) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      _showControls = true;
    });

    if (_isPlaying) {
      _hideControlsAfterDelay();
      _startVideoProgress();
    }
  }

  void _startVideoProgress() {
    if (_isPlaying && _currentPosition < _totalDuration) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted && _isPlaying) {
          setState(() {
            _currentPosition =
                Duration(seconds: _currentPosition.inSeconds + 1);
          });
          _startVideoProgress();
        }
      });
    }
  }

  void _seekTo(Duration position) {
    setState(() {
      _currentPosition = position;
      _showControls = true;
    });

    if (_isPlaying) {
      _hideControlsAfterDelay();
    }
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });

    if (_isFullscreen) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }
  }

  void _showContentDetails() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ContentDetailsSheetWidget(
        contentData: _contentData,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isVideo ? _buildVideoPlayer() : _buildImageViewer(),
    );
  }

  Widget _buildVideoPlayer() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showControls = !_showControls;
        });

        if (_showControls) {
          _hideControlsAfterDelay();
        }
      },
      onDoubleTapDown: (details) {
        final screenWidth = MediaQuery.of(context).size.width;
        final tapPosition = details.globalPosition.dx;

        if (tapPosition < screenWidth * 0.4) {
          // Left side - seek backward
          _seekTo(Duration(
              seconds: (_currentPosition.inSeconds - 10)
                  .clamp(0, _totalDuration.inSeconds)));
        } else if (tapPosition > screenWidth * 0.6) {
          // Right side - seek forward
          _seekTo(Duration(
              seconds: (_currentPosition.inSeconds + 10)
                  .clamp(0, _totalDuration.inSeconds)));
        }
      },
      onVerticalDragEnd: (details) {
        if (details.primaryVelocity! > 0) {
          // Swipe down - show content details
          _showContentDetails();
        }
      },
      child: Stack(
        children: [
          // Video player background
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Video thumbnail/preview
                  CustomImageWidget(
                    imageUrl: _contentData['thumbnailUrl'],
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  // Play overlay when paused
                  if (!_isPlaying)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      padding: EdgeInsets.all(4.w),
                      child: CustomIconWidget(
                        iconName: 'play_arrow',
                        color: Colors.white,
                        size: 16.w,
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Media controls overlay
          MediaPlayerControlsWidget(
            isPlaying: _isPlaying,
            isVideo: _isVideo,
            currentPosition: _currentPosition,
            totalDuration: _totalDuration,
            onPlayPause: _togglePlayPause,
            onSeek: _seekTo,
            onFullscreen: _toggleFullscreen,
            showControls: _showControls,
          ),

          // Progress indicator
          if (_isPlaying && !_showControls)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Container(
                  height: 0.5.h,
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  child: LinearProgressIndicator(
                    value: _totalDuration.inMilliseconds > 0
                        ? _currentPosition.inMilliseconds /
                            _totalDuration.inMilliseconds
                        : 0.0,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppTheme.primaryLight),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImageViewer() {
    final imageUrls = (_contentData['imageUrls'] as List<String>?) ??
        [_contentData['thumbnailUrl']];

    return ImageViewerWidget(
      imageUrls: imageUrls,
      initialIndex: 0,
    );
  }
}
