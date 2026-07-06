import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/items_provider.dart';
import '../services/items_service.dart';
import '../services/categories_service.dart';
import '../models/item.dart';
import '../models/category.dart' as models;
import '../utils/image_utils.dart';
import 'home_page.dart';
import 'search_page.dart';
import 'package:flutter/services.dart';

class BrowsePage extends StatefulWidget {
  final String? category_name;
  final int? category_id;

  const BrowsePage({super.key, this.category_name, this.category_id});

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  List<models.Category> _categories = [];
  List<Item> _items = [];
  List<Item> _filteredItems = [];
  bool _isLoadingCategories = true;
  bool _isLoadingItems = true;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  int _currentPage = 1;
  bool _hasMoreItems = true;
  String _selectedCondition = 'All';
  String _selectedStatus = 'available';
  bool _showDonationOnly = false;
  RangeValues _priceRange = const RangeValues(0, 1000);
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);

    // Set initial category if provided
    if (widget.category_name != null) {
      _selectedCategory = widget.category_name!;
    }

    debugPrint('BrowsePage: Initializing with category: $_selectedCategory');
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    debugPrint('BrowsePage: Starting initial data load');
    await Future.wait([
      _loadCategories(),
      _loadItems(),
    ]);
    debugPrint('BrowsePage: Initial data load completed');
  }

  Future<void> _loadCategories() async {
    try {
      debugPrint('BrowsePage: Loading categories');
      setState(() => _isLoadingCategories = true);
      _categories = await CategoriesService.getAllCategories();
      debugPrint('BrowsePage: Loaded ${_categories.length} categories');
    } catch (e) {
      debugPrint('BrowsePage: Error loading categories: $e');
    } finally {
      setState(() => _isLoadingCategories = false);
    }
  }

  Future<void> _loadItems({bool loadMore = false}) async {
    try {
      if (!loadMore) {
        setState(() => _isLoadingItems = true);
        _currentPage = 1;
      }

      debugPrint('BrowsePage: Loading items with params:');
      debugPrint('  - category_id: ${_selectedCategory != 'All' ? _getCategoryId(_selectedCategory) : null}');
      debugPrint('  - search: ${_searchQuery.isNotEmpty ? _searchQuery : null}');
      debugPrint('  - status: $_selectedStatus');
      debugPrint('  - is_for_donation: ${_showDonationOnly ? true : null}');
      debugPrint('  - page: $_currentPage');
      debugPrint('  - limit: 20');

      final items = await ItemsService.getItems(
        category_id: _selectedCategory != 'All' ? _getCategoryId(_selectedCategory) : null,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        status: _selectedStatus,
        is_for_donation: _showDonationOnly ? true : null,
        minPrice: _priceRange.start > 0 ? _priceRange.start.toString() : null,
        maxPrice: _priceRange.end < 1000 ? _priceRange.end.toString() : null,
        page: _currentPage,
        limit: 20,
      );

      debugPrint('BrowsePage: Received ${items.items.length} items');
      debugPrint('BrowsePage: Pagination - hasNext: ${items.pagination.hasNext}, total: ${items.pagination.total}');

      setState(() {
        if (loadMore) {
          _items.addAll(items.items);
        } else {
          _items = items.items;
        }
        _filteredItems = _items;
        _hasMoreItems = items.pagination.hasNext;
        _currentPage++;
      });

      debugPrint('BrowsePage: Updated state - _items: ${_items.length}, _filteredItems: ${_filteredItems.length}');
    } catch (e) {
      debugPrint('BrowsePage: Error loading items: $e');
      debugPrint('BrowsePage: Error type: ${e.runtimeType}');
    } finally {
      setState(() => _isLoadingItems = false);
    }
  }

  int? _getCategoryId(String category_name) {
    final category = _categories.firstWhere(
      (cat) => cat.category_name == category_name,
      orElse: () => models.Category(category_id: null, category_name: '', categoryDescription: ''),
    );
    return category.category_id;
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
      _currentPage = 1;
    });
    _loadItems();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _currentPage = 1;
    });
    _loadItems();
  }

  void _onConditionChanged(String condition) {
    setState(() {
      _selectedCondition = condition;
      _currentPage = 1;
    });
    _loadItems();
  }

  void _onStatusChanged(String status) {
    setState(() {
      _selectedStatus = status;
      _currentPage = 1;
    });
    _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Remove back button
        title: const Text(
          'Browse Items',
          style: TextStyle(
            color: Color(0xFF264653),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showFilters ? Icons.filter_list_off : Icons.filter_list,
              color: const Color(0xFF264653),
            ),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
            tooltip: _showFilters ? 'Hide Filters' : 'Show Filters',
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(120),
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search items...',
                      prefixIcon: const Icon(Icons.search, color: Colors.grey),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),

              // Category Tabs
              if (!_isLoadingCategories)
                Container(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _CategoryChip(
                        label: 'All',
                        isSelected: _selectedCategory == 'All',
                        onTap: () => _onCategoryChanged('All'),
                      ),
                      ..._categories.map((category) => _CategoryChip(
                        label: category.category_name ?? '',
                        isSelected: _selectedCategory == category.category_name,
                        onTap: () => _onCategoryChanged(category.category_name ?? ''),
                      )),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Filters Panel
          if (_showFilters)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF264653),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Condition Filter
                  const Text(
                    'Condition',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF264653),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        isSelected: _selectedCondition == 'All',
                        onTap: () => _onConditionChanged('All'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'New',
                        isSelected: _selectedCondition == 'new',
                        onTap: () => _onConditionChanged('new'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Used',
                        isSelected: _selectedCondition == 'secondhand',
                        onTap: () => _onConditionChanged('secondhand'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Status Filter
                  const Text(
                    'Status',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF264653),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _FilterChip(
                        label: 'Available',
                        isSelected: _selectedStatus == 'available',
                        onTap: () => _onStatusChanged('available'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Sold',
                        isSelected: _selectedStatus == 'sold',
                        onTap: () => _onStatusChanged('sold'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Price Range
                  const Text(
                    'Price Range',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF264653),
                    ),
                  ),
                  const SizedBox(height: 8),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 1000,
                    divisions: 20,
                    labels: RangeLabels(
                      'GHs ${_priceRange.start.round()}',
                      'GHs ${_priceRange.end.round()}',
                    ),
                    onChanged: (RangeValues values) {
                      setState(() {
                        _priceRange = values;
                      });
                      _loadItems();
                    },
                    activeColor: const Color(0xFF264653),
                  ),

                  const SizedBox(height: 16),

                  // Donation Only
                  Row(
                    children: [
                      const Text(
                        'Donation Items Only',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF264653),
                        ),
                      ),
                      const Spacer(),
                      Switch(
                        value: _showDonationOnly,
                        onChanged: (value) {
                          setState(() {
                            _showDonationOnly = value;
                          });
                          _loadItems();
                        },
                        activeColor: const Color(0xFF264653),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Apply Filters Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _showFilters = false;
                        });
                        _loadItems();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF264653),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Apply Filters'),
                    ),
                  ),
                ],
              ),
            ),

          // Items List
          Expanded(
            child: _isLoadingItems && _items.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : _filteredItems.isEmpty
                    ? _buildEmptyState()
                    : _buildItemsGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _searchQuery.isNotEmpty ? Icons.search_off : Icons.inventory_2_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'No items found for "$_searchQuery"'
                : 'No items available',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try different keywords or browse all categories'
                : 'Check back later for new items',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildItemsGrid() {
    return RefreshIndicator(
      onRefresh: () async {
        _currentPage = 1;
        await _loadItems();
      },
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: _filteredItems.length + (_hasMoreItems ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _filteredItems.length) {
            // Load more indicator
            _loadItems(loadMore: true);
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            );
          }

          final item = _filteredItems[index];
          return _ItemCard(
            item: item,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailPage(item: item),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF264653),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => onTap(),
        backgroundColor: Colors.grey[100],
        selectedColor: const Color(0xFF264653),
        checkmarkColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF264653),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.grey[100],
      selectedColor: const Color(0xFF264653),
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback onTap;

  const _ItemCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 100, maxHeight: 150),
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  color: Color(0xFFF8F9FA),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: item.image_url != null && item.image_url!.isNotEmpty
                      ? Image.network(
                          ImageUtils.getImageUrl(item.image_url, width: 200, height: 150),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: Colors.grey[200],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.image_not_supported,
                                size: 40,
                                color: Colors.grey,
                              ),
                            );
                          },
                        )
                      : Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: Text(
                              'No Image',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ),
                        ),
                ),
              ),
            ),

            // Item Details
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Price
                    Text(
                      item.formattedPrice,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF264653),
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Title
                    Text(
                      item.item_name ?? 'Unnamed Item',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}