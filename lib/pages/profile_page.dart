import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/auth_provider.dart';
import '../services/user_service.dart';
import '../services/items_service.dart';
import '../services/cache_service.dart';
import '../services/messages_service.dart';
import '../models/user.dart';
import 'post_item_page.dart';
import 'settings_page.dart';
import 'edit_profile_page.dart';
import 'my_items_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _userStats;
  List<Map<String, dynamic>> _userItems = [];
  List<Map<String, dynamic>> _soldItems = [];
  int _unreadMessagesCount = 0;
  bool _isLoadingStats = true;
  bool _isLoadingItems = true;
  bool _isLoadingSoldItems = true;
  bool _isLoadingMessages = true;
  String _selectedFilter = 'all'; // 'all', 'available', 'sold'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserData();
    });
  }

  Future<void> _loadUserData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.user;

    if (user?.userId == null) {
      debugPrint('ProfilePage: No user ID available');
      return;
    }

    try {
      // Load user stats
      await _loadUserStats();

      // Load user items using user_id
      await _loadUserItems();

      // Load sold items
      await _loadSoldItems();

      // Load messages count
      await _loadUnreadMessagesCount();

    } catch (e) {
      debugPrint('ProfilePage: Error loading user data: $e');
    }
  }

  Future<void> _loadUserStats() async {
    try {
      setState(() => _isLoadingStats = true);

      // Try to get cached stats first
      final cachedStats = await _getCachedUserStats();
      if (cachedStats != null) {
        _userStats = cachedStats;
        setState(() => _isLoadingStats = false);
        // Load fresh data in background
        _loadFreshUserStats();
      } else {
        // No cache, load from API
        _userStats = await UserService.getUserStats();
        await _cacheUserStats(_userStats);
      }
    } catch (e) {
      debugPrint('Error loading user stats: $e');
      // Try to use cached data as fallback
      final cachedStats = await _getCachedUserStats();
      if (cachedStats != null) {
        _userStats = cachedStats;
      }
    } finally {
      setState(() => _isLoadingStats = false);
    }
  }

  Future<void> _loadFreshUserStats() async {
    try {
      final freshStats = await UserService.getUserStats();
      await _cacheUserStats(freshStats);
      if (mounted) {
        setState(() => _userStats = freshStats);
      }
    } catch (e) {
      debugPrint('Error loading fresh user stats: $e');
    }
  }

  Future<Map<String, dynamic>?> _getCachedUserStats() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = Provider.of<AuthProvider>(context, listen: false).user?.userId;
    if (userId != null) {
      final statsJson = prefs.getString('user_stats_$userId');
      if (statsJson != null) {
        try {
          return Map<String, dynamic>.from(jsonDecode(statsJson));
        } catch (e) {
          debugPrint('Error parsing cached user stats: $e');
        }
      }
    }
    return null;
  }

  Future<void> _cacheUserStats(Map<String, dynamic>? stats) async {
    if (stats != null) {
      final prefs = await SharedPreferences.getInstance();
      final userId = Provider.of<AuthProvider>(context, listen: false).user?.userId;
      if (userId != null) {
        await prefs.setString('user_stats_$userId', jsonEncode(stats));
      }
    }
  }

  Future<void> _loadUserItems() async {
    try {
      setState(() => _isLoadingItems = true);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user?.userId != null) {
        // Load items from API using user_id
        _userItems = await UserService.getUserItems(authProvider.user!.userId!);
      }
    } catch (e) {
      debugPrint('Error loading user items: $e');
      _userItems = [];
    } finally {
      setState(() => _isLoadingItems = false);
    }
  }

  Future<void> _loadFreshUserItems(int userId) async {
    try {
      final freshItems = await UserService.getUserItems(userId);
      await _cacheUserItems(userId, freshItems);
      if (mounted) {
        setState(() => _userItems = freshItems);
      }
    } catch (e) {
      debugPrint('Error loading fresh user items: $e');
    }
  }

  Future<List<Map<String, dynamic>>?> _getCachedUserItems(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = prefs.getString('user_items_$userId');
    if (itemsJson != null) {
      try {
        final itemsList = jsonDecode(itemsJson) as List<dynamic>;
        return itemsList.map((item) => Map<String, dynamic>.from(item)).toList();
      } catch (e) {
        debugPrint('Error parsing cached user items: $e');
      }
    }
    return null;
  }

  Future<void> _cacheUserItems(int userId, List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_items_$userId', jsonEncode(items));
  }

  Future<void> _loadSoldItems() async {
    try {
      setState(() => _isLoadingSoldItems = true);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user?.userId != null) {
        _soldItems = await UserService.getUserItems(authProvider.user!.userId!, status: 'sold');
      }
    } catch (e) {
      debugPrint('Error loading sold items: $e');
      _soldItems = [];
    } finally {
      setState(() => _isLoadingSoldItems = false);
    }
  }

  Future<void> _loadUnreadMessagesCount() async {
    try {
      setState(() => _isLoadingMessages = true);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user?.userId != null) {
        _unreadMessagesCount = await MessagesService.getUnreadMessageCount(authProvider.user!.userId!);
      }
    } catch (e) {
      debugPrint('Error loading unread messages count: $e');
      _unreadMessagesCount = 0;
    } finally {
      setState(() => _isLoadingMessages = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: RefreshIndicator(
        onRefresh: _loadUserData,
        child: CustomScrollView(
          slivers: [
            // Profile Header
            SliverToBoxAdapter(
              child: _buildProfileHeader(user),
            ),

            // Stats Cards
            SliverToBoxAdapter(
              child: _buildStatsSection(),
            ),

            // Quick Actions
            SliverToBoxAdapter(
              child: _buildQuickActions(),
            ),

            // My Items Section
            SliverToBoxAdapter(
              child: _buildMyItemsHeader(),
            ),

            // Items Grid
            _buildItemsGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(User? user) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF264653),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          // Profile Picture
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey[200],
              backgroundImage: user?.profileImageUrl != null
                  ? NetworkImage(user!.profileImageUrl!)
                  : null,
              child: user?.profileImageUrl == null
                  ? Text(
                      (user?.firstName ?? 'U')[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF264653),
                      ),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),

          // Name and Email
          Text(
            '${user?.firstName ?? 'User'} ${user?.lastName ?? ''}'.trim(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? 'user@university.edu',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.8),
            ),
          ),

          const SizedBox(height: 20),

          // Edit Profile Button
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EditProfilePage()),
              );
            },
            icon: const Icon(Icons.edit, color: Color(0xFF264653)),
            label: const Text('Edit Profile'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF264653),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    if (_isLoadingStats || _isLoadingMessages) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildStatCard(
            'Items Listed',
            (_userStats?['total_items'] ?? 0).toString(),
            Icons.inventory_2,
            Colors.blue,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Items Sold',
            (_userStats?['sold_items'] ?? 0).toString(),
            Icons.check_circle,
            Colors.green,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Messages',
            _unreadMessagesCount > 0 ? '$_unreadMessagesCount' : (_userStats?['total_messages'] ?? 0).toString(),
            _unreadMessagesCount > 0 ? Icons.mark_email_unread : Icons.message,
            _unreadMessagesCount > 0 ? Colors.red : Colors.orange,
            subtitle: _unreadMessagesCount > 0 ? 'unread' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, {String? subtitle}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF264653),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF264653),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildActionButton(
                'Post Item',
                Icons.add_circle,
                Colors.blue,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PostItemPage()),
                  );
                },
              ),
              const SizedBox(width: 12),
              _buildActionButton(
                'Settings',
                Icons.settings,
                Colors.grey,
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SettingsPage()),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF264653),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyItemsHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'My Items',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF264653),
                ),
              ),
              TextButton(
                onPressed: () {
                  // Navigate to dedicated My Items page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MyItemsPage(),
                    ),
                  );
                },
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: Color(0xFF264653),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Filter Tabs
          Row(
            children: [
              _buildFilterTab('All', 'all'),
              const SizedBox(width: 8),
              _buildFilterTab('Available', 'available'),
              const SizedBox(width: 8),
              _buildFilterTab('Sold', 'sold'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String label, String filter) {
    final isSelected = _selectedFilter == filter;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _selectedFilter = filter);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF264653) : Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemsGrid() {
    if (_isLoadingItems || (_selectedFilter == 'sold' && _isLoadingSoldItems)) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    // Get items based on selected filter
    List<Map<String, dynamic>> displayItems;
    switch (_selectedFilter) {
      case 'available':
        displayItems = _userItems.where((item) => item['status'] == 'available').toList();
        break;
      case 'sold':
        displayItems = _soldItems;
        break;
      default: // 'all'
        displayItems = [..._userItems, ..._soldItems];
    }

    if (displayItems.isEmpty) {
      String message;
      String subtitle;
      switch (_selectedFilter) {
        case 'available':
          message = 'No available items';
          subtitle = 'Your available items will appear here';
          break;
        case 'sold':
          message = 'No sold items yet';
          subtitle = 'Items you\'ve sold will appear here';
          break;
        default:
          message = 'No items listed yet';
          subtitle = 'Start selling by posting your first item';
      }

      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = displayItems[index];
            return _buildSimpleItemRow(item);
          },
          childCount: displayItems.length,
        ),
      ),
    );
  }

  Widget _buildSimpleItemRow(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Status indicator
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: _getStatusColor(item['status']),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),

          // Item name
          Expanded(
            child: Text(
              item['item_name'] ?? 'Unnamed Item',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF264653),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Price
          Text(
            item['formatted_price'] ?? item['item_price'] ?? 'N/A',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.green,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'sold':
        return Colors.red;
      case 'reserved':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}