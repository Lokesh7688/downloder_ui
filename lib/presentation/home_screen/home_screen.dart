import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/admob_banner_widget.dart';
import './widgets/app_header_widget.dart';
import './widgets/bottom_navigation_widget.dart';
import './widgets/download_button_widget.dart';
import './widgets/recent_downloads_widget.dart';
import './widgets/url_input_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _urlController = TextEditingController();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  bool _isDarkMode = false;
  bool _isLoading = false;
  String _currentLanguage = 'EN';
  String? _urlError;
  int _currentNavIndex = 0;

  // Mock recent downloads data
  final List<Map<String, dynamic>> _recentDownloads = [
    {
      'id': '1',
      'title': 'Amazing Dance Reel',
      'type': 'reel',
      'thumbnail':
          'https://images.pexels.com/photos/3094215/pexels-photo-3094215.jpeg?auto=compress&cs=tinysrgb&w=400',
      'downloadDate': DateTime.now().subtract(const Duration(hours: 2)),
      'url': 'https://www.instagram.com/reel/example1/',
      'filePath': '/storage/downloads/reel_1.mp4',
    },
    {
      'id': '2',
      'title': 'Beautiful Sunset Post',
      'type': 'post',
      'thumbnail':
          'https://images.pexels.com/photos/1181677/pexels-photo-1181677.jpeg?auto=compress&cs=tinysrgb&w=400',
      'downloadDate': DateTime.now().subtract(const Duration(days: 1)),
      'url': 'https://www.instagram.com/p/example2/',
      'filePath': '/storage/downloads/post_2.jpg',
    },
    {
      'id': '3',
      'title': 'Cooking Tutorial Story',
      'type': 'story',
      'thumbnail':
          'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=400',
      'downloadDate': DateTime.now().subtract(const Duration(days: 2)),
      'url': 'https://www.instagram.com/stories/example3/',
      'filePath': '/storage/downloads/story_3.mp4',
    },
    {
      'id': '4',
      'title': 'Travel IGTV Episode',
      'type': 'igtv',
      'thumbnail':
          'https://images.pexels.com/photos/1371360/pexels-photo-1371360.jpeg?auto=compress&cs=tinysrgb&w=400',
      'downloadDate': DateTime.now().subtract(const Duration(days: 3)),
      'url': 'https://www.instagram.com/tv/example4/',
      'filePath': '/storage/downloads/igtv_4.mp4',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserPreferences();
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _loadUserPreferences() {
    // Load saved preferences (theme, language)
    // This would typically use SharedPreferences
    setState(() {
      _isDarkMode = false;
      _currentLanguage = 'EN';
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });

    // Save preference
    // SharedPreferences would be used here

    // Show feedback
    Fluttertoast.showToast(
      msg: _isDarkMode ? 'Dark mode enabled' : 'Light mode enabled',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _toggleLanguage() {
    setState(() {
      _currentLanguage = _currentLanguage == 'EN' ? 'हिं' : 'EN';
    });

    // Save preference and update app locale
    // This would typically trigger app-wide language change

    Fluttertoast.showToast(
      msg: _currentLanguage == 'EN' ? 'Language: English' : 'भाषा: हिंदी',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  Future<void> _pasteFromClipboard() async {
    try {
      final clipboardData = await Clipboard.getData('text/plain');
      if (clipboardData?.text != null) {
        _urlController.text = clipboardData!.text!;
        _validateUrl(clipboardData.text!);

        // Haptic feedback
        HapticFeedback.lightImpact();

        Fluttertoast.showToast(
          msg: 'URL pasted successfully',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to paste from clipboard',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  void _validateUrl(String url) {
    setState(() {
      if (url.isEmpty) {
        _urlError = null;
      } else if (!_isValidInstagramUrl(url)) {
        _urlError = 'Please enter a valid Instagram URL';
      } else {
        _urlError = null;
      }
    });
  }

  bool _isValidInstagramUrl(String url) {
    final instagramRegex = RegExp(
      r'^https?:\/\/(www\.)?instagram\.com\/(p|reel|stories|tv)\/[a-zA-Z0-9_-]+\/?(\?.*)?$',
      caseSensitive: false,
    );
    return instagramRegex.hasMatch(url);
  }

  Future<void> _downloadContent() async {
    if (_urlController.text.isEmpty) {
      Fluttertoast.showToast(
        msg: 'Please enter an Instagram URL',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
      return;
    }

    if (!_isValidInstagramUrl(_urlController.text)) {
      setState(() {
        _urlError = 'Please enter a valid Instagram URL';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate download process
      await Future.delayed(const Duration(seconds: 2));

      // Navigate to content preview screen
      Navigator.pushNamed(context, '/content-preview-screen');

      // Clear URL after successful navigation
      _urlController.clear();
      setState(() {
        _urlError = null;
      });

      Fluttertoast.showToast(
        msg: 'Content loaded successfully',
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to load content. Please try again.',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshRecentDownloads() async {
    // Simulate refresh
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      // In a real app, this would fetch updated data
    });

    Fluttertoast.showToast(
      msg: 'Downloads refreshed',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _onRecentDownloadTap(Map<String, dynamic> item) {
    // Navigate to built-in media player
    Navigator.pushNamed(context, '/built-in-media-player-screen');
  }

  void _onRecentDownloadLongPress(Map<String, dynamic> item) {
    _showDownloadContextMenu(item);
  }

  void _showDownloadContextMenu(Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: EdgeInsets.symmetric(vertical: 2.h),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'share',
                  color: Theme.of(context).colorScheme.onSurface,
                  size: 24,
                ),
                title: Text('Share'),
                onTap: () {
                  Navigator.pop(context);
                  _shareDownload(item);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'visibility',
                  color: Theme.of(context).colorScheme.onSurface,
                  size: 24,
                ),
                title: Text('View'),
                onTap: () {
                  Navigator.pop(context);
                  _onRecentDownloadTap(item);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'delete',
                  color: AppTheme.errorColor,
                  size: 24,
                ),
                title: Text(
                  'Delete',
                  style: TextStyle(color: AppTheme.errorColor),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _deleteDownload(item);
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  void _shareDownload(Map<String, dynamic> item) {
    // Implement share functionality
    Fluttertoast.showToast(
      msg: 'Sharing ${item['title']}',
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _deleteDownload(Map<String, dynamic> item) {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Download'),
        content: Text('Are you sure you want to delete "${item['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _recentDownloads
                    .removeWhere((download) => download['id'] == item['id']);
              });
              Fluttertoast.showToast(
                msg: 'Download deleted',
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
            },
            child: Text(
              'Delete',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _currentNavIndex = index;
    });

    switch (index) {
      case 0:
        // Already on home screen
        break;
      case 1:
        Navigator.pushNamed(context, '/trending-reels-screen');
        break;
      case 2:
        Navigator.pushNamed(context, '/downloads-screen');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? AppTheme.darkTheme : AppTheme.lightTheme,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              // Sticky Header
              AppHeaderWidget(
                isDarkMode: _isDarkMode,
                onThemeToggle: _toggleTheme,
                onLanguageToggle: _toggleLanguage,
                currentLanguage: _currentLanguage,
              ),

              // Main Content
              Expanded(
                child: RefreshIndicator(
                  key: _refreshIndicatorKey,
                  onRefresh: _refreshRecentDownloads,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 2.h),

                        // Welcome Section
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _currentLanguage == 'EN'
                                    ? 'Download Instagram Content'
                                    : 'इंस्टाग्राम कंटेंट डाउनलोड करें',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              SizedBox(height: 1.h),
                              Text(
                                _currentLanguage == 'EN'
                                    ? 'Paste any Instagram URL to download Reels, Posts, Stories & IGTV in HD quality'
                                    : 'HD गुणवत्ता में रील्स, पोस्ट, स्टोरीज और IGTV डाउनलोड करने के लिए कोई भी इंस्टाग्राम URL पेस्ट करें',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 3.h),

                        // URL Input
                        UrlInputWidget(
                          controller: _urlController,
                          onChanged: _validateUrl,
                          onPaste: _pasteFromClipboard,
                          errorText: _urlError,
                        ),

                        // Download Button
                        DownloadButtonWidget(
                          onPressed: _downloadContent,
                          isLoading: _isLoading,
                          isEnabled: _urlController.text.isNotEmpty &&
                              _urlError == null,
                        ),

                        SizedBox(height: 3.h),

                        // Recent Downloads
                        RecentDownloadsWidget(
                          recentDownloads: _recentDownloads,
                          onItemTap: _onRecentDownloadTap,
                          onItemLongPress: _onRecentDownloadLongPress,
                        ),

                        SizedBox(height: 2.h),

                        // AdMob Banner
                        const AdMobBannerWidget(),

                        SizedBox(height: 2.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Bottom Navigation
        bottomNavigationBar: BottomNavigationWidget(
          currentIndex: _currentNavIndex,
          onTap: _onBottomNavTap,
        ),
      ),
    );
  }
}
