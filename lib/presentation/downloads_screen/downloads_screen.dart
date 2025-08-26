import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/download_item_widget.dart';
import './widgets/downloads_header_widget.dart';
import './widgets/empty_downloads_widget.dart';
import './widgets/sort_options_widget.dart';
import './widgets/storage_usage_widget.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({Key? key}) : super(key: key);

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isSelectionMode = false;
  bool _isGridView = false;
  SortOption _currentSort = SortOption.dateNewest;
  Set<int> _selectedItems = {};
  List<Map<String, dynamic>> _filteredDownloads = [];
  bool _isRefreshing = false;

  // Mock data for downloads
  final List<Map<String, dynamic>> _mockDownloads = [
    {
      "id": 1,
      "title": "Amazing Sunset Reel",
      "contentType": "reel",
      "fileSize": "15.2 MB",
      "downloadDate": "2025-08-25",
      "thumbnailUrl":
          "https://images.pexels.com/photos/1287145/pexels-photo-1287145.jpeg?auto=compress&cs=tinysrgb&w=400",
      "filePath": "/storage/downloads/sunset_reel.mp4",
      "caption": "Beautiful sunset over the ocean #sunset #nature #peaceful",
      "hashtags": ["sunset", "nature", "peaceful"],
      "sizeBytes": 15943680.0,
      "timestamp": DateTime.now().subtract(const Duration(hours: 2)),
    },
    {
      "id": 2,
      "title": "Cooking Tutorial Story",
      "contentType": "story",
      "fileSize": "8.7 MB",
      "downloadDate": "2025-08-24",
      "thumbnailUrl":
          "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=400",
      "filePath": "/storage/downloads/cooking_story.mp4",
      "caption": "Quick pasta recipe for busy weekdays #cooking #pasta #recipe",
      "hashtags": ["cooking", "pasta", "recipe"],
      "sizeBytes": 9126912.0,
      "timestamp": DateTime.now().subtract(const Duration(days: 1)),
    },
    {
      "id": 3,
      "title": "Travel Photography Post",
      "contentType": "post",
      "fileSize": "3.4 MB",
      "downloadDate": "2025-08-23",
      "thumbnailUrl":
          "https://images.pexels.com/photos/1450360/pexels-photo-1450360.jpeg?auto=compress&cs=tinysrgb&w=400",
      "filePath": "/storage/downloads/travel_post.jpg",
      "caption":
          "Exploring the mountains of Switzerland #travel #mountains #switzerland",
      "hashtags": ["travel", "mountains", "switzerland"],
      "sizeBytes": 3565158.4,
      "timestamp": DateTime.now().subtract(const Duration(days: 2)),
    },
    {
      "id": 4,
      "title": "Fitness Workout IGTV",
      "contentType": "igtv",
      "fileSize": "42.1 MB",
      "downloadDate": "2025-08-22",
      "thumbnailUrl":
          "https://images.pexels.com/photos/416778/pexels-photo-416778.jpeg?auto=compress&cs=tinysrgb&w=400",
      "filePath": "/storage/downloads/fitness_igtv.mp4",
      "caption":
          "Full body workout routine for beginners #fitness #workout #health",
      "hashtags": ["fitness", "workout", "health"],
      "sizeBytes": 44140544.0,
      "timestamp": DateTime.now().subtract(const Duration(days: 3)),
    },
    {
      "id": 5,
      "title": "Art Tutorial Reel",
      "contentType": "reel",
      "fileSize": "12.8 MB",
      "downloadDate": "2025-08-21",
      "thumbnailUrl":
          "https://images.pexels.com/photos/1266808/pexels-photo-1266808.jpeg?auto=compress&cs=tinysrgb&w=400",
      "filePath": "/storage/downloads/art_reel.mp4",
      "caption":
          "Watercolor painting techniques for beginners #art #painting #tutorial",
      "hashtags": ["art", "painting", "tutorial"],
      "sizeBytes": 13421772.8,
      "timestamp": DateTime.now().subtract(const Duration(days: 4)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _filteredDownloads = List.from(_mockDownloads);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredDownloads = List.from(_mockDownloads);
      } else {
        _filteredDownloads = _mockDownloads.where((item) {
          final title = (item['title'] as String).toLowerCase();
          final caption = (item['caption'] as String).toLowerCase();
          final hashtags = (item['hashtags'] as List).join(' ').toLowerCase();
          return title.contains(query) ||
              caption.contains(query) ||
              hashtags.contains(query);
        }).toList();
      }
      _applySorting();
    });
  }

  void _applySorting() {
    setState(() {
      switch (_currentSort) {
        case SortOption.dateNewest:
          _filteredDownloads.sort((a, b) => (b['timestamp'] as DateTime)
              .compareTo(a['timestamp'] as DateTime));
          break;
        case SortOption.dateOldest:
          _filteredDownloads.sort((a, b) => (a['timestamp'] as DateTime)
              .compareTo(b['timestamp'] as DateTime));
          break;
        case SortOption.sizeLargest:
          _filteredDownloads.sort((a, b) =>
              (b['sizeBytes'] as double).compareTo(a['sizeBytes'] as double));
          break;
        case SortOption.sizeSmallest:
          _filteredDownloads.sort((a, b) =>
              (a['sizeBytes'] as double).compareTo(b['sizeBytes'] as double));
          break;
        case SortOption.typeVideos:
          _filteredDownloads.sort((a, b) {
            final aIsVideo =
                ['reel', 'story', 'igtv'].contains(a['contentType']);
            final bIsVideo =
                ['reel', 'story', 'igtv'].contains(b['contentType']);
            if (aIsVideo && !bIsVideo) return -1;
            if (!aIsVideo && bIsVideo) return 1;
            return 0;
          });
          break;
        case SortOption.typePosts:
          _filteredDownloads.sort((a, b) {
            final aIsPost = a['contentType'] == 'post';
            final bIsPost = b['contentType'] == 'post';
            if (aIsPost && !bIsPost) return -1;
            if (!aIsPost && bIsPost) return 1;
            return 0;
          });
          break;
        case SortOption.nameAZ:
          _filteredDownloads.sort(
              (a, b) => (a['title'] as String).compareTo(b['title'] as String));
          break;
        case SortOption.nameZA:
          _filteredDownloads.sort(
              (a, b) => (b['title'] as String).compareTo(a['title'] as String));
          break;
      }
    });
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedItems.clear();
      }
    });
  }

  void _selectAll() {
    setState(() {
      _selectedItems =
          _filteredDownloads.map((item) => item['id'] as int).toSet();
    });
  }

  void _clearSelection() {
    setState(() {
      _isSelectionMode = false;
      _selectedItems.clear();
    });
  }

  void _toggleItemSelection(int itemId) {
    setState(() {
      if (_selectedItems.contains(itemId)) {
        _selectedItems.remove(itemId);
      } else {
        _selectedItems.add(itemId);
      }
    });
  }

  void _shareItem(Map<String, dynamic> item) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing "${item['title']}"...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _deleteItem(Map<String, dynamic> item) {
    setState(() {
      _mockDownloads.removeWhere((download) => download['id'] == item['id']);
      _filteredDownloads
          .removeWhere((download) => download['id'] == item['id']);
      _selectedItems.remove(item['id']);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${item['title']}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _mockDownloads.add(item);
              _onSearchChanged();
            });
          },
        ),
      ),
    );
  }

  void _shareSelectedItems() {
    final selectedCount = _selectedItems.length;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing $selectedCount items...'),
        duration: const Duration(seconds: 2),
      ),
    );
    _clearSelection();
  }

  void _deleteSelectedItems() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Selected Items'),
          content: Text(
              'Are you sure you want to delete ${_selectedItems.length} items? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _mockDownloads.removeWhere(
                      (item) => _selectedItems.contains(item['id']));
                  _filteredDownloads.removeWhere(
                      (item) => _selectedItems.contains(item['id']));
                });
                _clearSelection();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Selected items deleted')),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.lightTheme.colorScheme.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _openMediaPlayer(Map<String, dynamic> item) {
    Navigator.pushNamed(context, '/built-in-media-player-screen');
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SortOptionsWidget(
        currentSort: _currentSort,
        onSortChanged: (sortOption) {
          setState(() {
            _currentSort = sortOption;
          });
          _applySorting();
        },
      ),
    );
  }

  Future<void> _onRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate refresh delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isRefreshing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Downloads refreshed'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  Map<String, double> _getContentTypeBreakdown() {
    final breakdown = <String, double>{};
    for (final item in _mockDownloads) {
      final contentType = item['contentType'] as String;
      final size = item['sizeBytes'] as double;

      final key = contentType == 'reel'
          ? 'Reels'
          : contentType == 'story'
              ? 'Stories'
              : contentType == 'igtv'
                  ? 'IGTV'
                  : 'Posts';

      breakdown[key] = (breakdown[key] ?? 0) + size;
    }
    return breakdown;
  }

  double _getTotalUsedSpace() {
    return _mockDownloads.fold(
        0.0, (sum, item) => sum + (item['sizeBytes'] as double));
  }

  @override
  Widget build(BuildContext context) {
    final bool hasDownloads = _filteredDownloads.isNotEmpty;
    final double totalUsedSpace = _getTotalUsedSpace();
    final double totalAvailableSpace = 32 * 1024 * 1024 * 1024; // 32 GB

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            DownloadsHeaderWidget(
              searchController: _searchController,
              isSelectionMode: _isSelectionMode,
              selectedCount: _selectedItems.length,
              onToggleSelectionMode: _toggleSelectionMode,
              onClearSelection: _clearSelection,
              onSelectAll: _selectAll,
              onShowSortOptions: _showSortOptions,
              onSearchChanged: (query) => _onSearchChanged(),
            ),
            Expanded(
              child: hasDownloads
                  ? RefreshIndicator(
                      onRefresh: _onRefresh,
                      child: CustomScrollView(
                        controller: _scrollController,
                        slivers: [
                          SliverToBoxAdapter(
                            child: StorageUsageWidget(
                              usedSpace: totalUsedSpace,
                              totalSpace: totalAvailableSpace,
                              contentTypeBreakdown: _getContentTypeBreakdown(),
                            ),
                          ),
                          SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final item = _filteredDownloads[index];
                                final itemId = item['id'] as int;

                                return DownloadItemWidget(
                                  downloadItem: item,
                                  isSelected: _selectedItems.contains(itemId),
                                  isSelectionMode: _isSelectionMode,
                                  onTap: () {
                                    if (_isSelectionMode) {
                                      _toggleItemSelection(itemId);
                                    } else {
                                      _openMediaPlayer(item);
                                    }
                                  },
                                  onLongPress: () {
                                    if (!_isSelectionMode) {
                                      _toggleSelectionMode();
                                      _toggleItemSelection(itemId);
                                    }
                                  },
                                  onSelectionChanged: (selected) {
                                    if (selected == true) {
                                      _toggleItemSelection(itemId);
                                    }
                                  },
                                  onShare: () => _shareItem(item),
                                  onDelete: () => _deleteItem(item),
                                );
                              },
                              childCount: _filteredDownloads.length,
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: SizedBox(height: 10.h),
                          ),
                        ],
                      ),
                    )
                  : EmptyDownloadsWidget(
                      onGoToHome: () {
                        Navigator.pushNamed(context, '/home-screen');
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: _isSelectionMode && _selectedItems.isNotEmpty
          ? Container(
              margin: EdgeInsets.only(bottom: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  FloatingActionButton.extended(
                    onPressed: _shareSelectedItems,
                    backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                    icon: CustomIconWidget(
                      iconName: 'share',
                      size: 20,
                      color: Colors.white,
                    ),
                    label: const Text('Share'),
                  ),
                  FloatingActionButton.extended(
                    onPressed: _deleteSelectedItems,
                    backgroundColor: AppTheme.lightTheme.colorScheme.error,
                    icon: CustomIconWidget(
                      iconName: 'delete',
                      size: 20,
                      color: Colors.white,
                    ),
                    label: const Text('Delete'),
                  ),
                ],
              ),
            )
          : null,
      bottomNavigationBar: Container(
        height: 10.h,
        decoration: BoxDecoration(
          color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).shadowColor.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildBottomNavItem(
              context,
              'Home',
              'home',
              false,
              () => Navigator.pushNamed(context, '/home-screen'),
            ),
            _buildBottomNavItem(
              context,
              'Trending',
              'trending_up',
              false,
              () => Navigator.pushNamed(context, '/trending-reels-screen'),
            ),
            _buildBottomNavItem(
              context,
              'Downloads',
              'download',
              true,
              null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavItem(
    BuildContext context,
    String label,
    String iconName,
    bool isActive,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 1.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: iconName,
              size: 24,
              color: isActive
                  ? AppTheme.lightTheme.colorScheme.primary
                  : Theme.of(context)
                      .bottomNavigationBarTheme
                      .unselectedItemColor,
            ),
            SizedBox(height: 0.5.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive
                    ? AppTheme.lightTheme.colorScheme.primary
                    : Theme.of(context)
                        .bottomNavigationBarTheme
                        .unselectedItemColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
