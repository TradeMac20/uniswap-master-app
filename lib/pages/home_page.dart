import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/items_provider.dart';
import '../providers/wishlist_provider.dart';
import '../providers/cart_provider.dart';
import '../models/item.dart';
import '../utils/image_utils.dart';
import '../services/items_service.dart';
import 'post_item_page.dart';
import 'reviews_page.dart';
import 'browse_page.dart';
import 'add_review_page.dart';
import 'chat_page.dart';
import 'view_all_reviews_page.dart';
import 'notifications_page.dart';

// 🔹 Product Model (keeping for compatibility, but will use Item from backend)
class Product {
  final String image;
  final String title;
  final String price;
  final String location;

  Product({
    required this.image,
    required this.title,
    required this.price,
    required this.location,
  });

  // Factory to create Product from Item
  factory Product.fromItem(Item item) {
    return Product(
      image: ImageUtils.getProductPlaceholder(200, 200),
      title: item.item_name ?? 'Unknown Item',
      price: item.formattedPrice,
      location: 'Campus', // Default location since backend doesn't have location
    );
  }
}


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _selectedCategory = 'All'; // Track selected category - default to 'All'

  @override
  void initState() {
    super.initState();
    // Load data when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final itemsProvider = Provider.of<ItemsProvider>(context, listen: false);
      itemsProvider.refreshData().then((_) {
        // After data is loaded, filter to show all items by default
        itemsProvider.filterFeaturedItemsByCategory('All');
      });
    });
  }

  void _filterHotDealsByAll() {
    // Show all hot deals when "All" is selected
    setState(() {
      _selectedCategory = 'All';
    });
    final itemsProvider = Provider.of<ItemsProvider>(context, listen: false);
    itemsProvider.filterFeaturedItemsByCategory('All');
  }

  void _navigateToCategory(String category_name, {int? category_id}) {
    // Navigate to browse page with category filter
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BrowsePage(
          category_name: category_name,
          category_id: category_id,
        ),
      ),
    );
  }

  void _filterHotDealsByCategory(String category_name) {
    // Filter the hot deals by category
    setState(() {
      _selectedCategory = category_name;
    });
    final itemsProvider = Provider.of<ItemsProvider>(context, listen: false);
    itemsProvider.filterFeaturedItemsByCategory(category_name);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final itemsProvider = Provider.of<ItemsProvider>(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Text(
              'Uniswap',
              style: TextStyle(
                color: Color(0xFF264653),
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Color(0xFF264653)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsPage(),
                  ),
                );
              },
              tooltip: 'Notifications',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PostItemPage()),
          );
        },
        backgroundColor: const Color(0xFF264653),
        elevation: 6,
        child: const Icon(Icons.add_shopping_cart, color: Colors.white),
        tooltip: 'Post Item',
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20), // Add top spacing

          // 🔹 Categories Scroll
          SizedBox(
            height: 100,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                CategoryItem(
                  icon: Icons.all_inclusive,
                  label: "All",
                  color: const Color(0xFF264653),
                  onTap: _filterHotDealsByAll,
                  isSelected: _selectedCategory == "All",
                ),
                CategoryItem(
                  icon: Icons.computer,
                  label: "Electronics",
                  color: const Color(0xFF4A90E2),
                  onTap: () => _filterHotDealsByCategory("Electronics"),
                  isSelected: _selectedCategory == "Electronics",
                ),
                CategoryItem(
                  icon: Icons.chair,
                  label: "Furniture",
                  color: const Color(0xFF7B68EE),
                  onTap: () => _filterHotDealsByCategory("Furniture"),
                  isSelected: _selectedCategory == "Furniture",
                ),
                CategoryItem(
                  icon: Icons.book,
                  label: "Books",
                  color: const Color(0xFF50C878),
                  onTap: () => _filterHotDealsByCategory("Books"),
                  isSelected: _selectedCategory == "Books",
                ),
                CategoryItem(
                  icon: Icons.kitchen,
                  label: "Kitchenware",
                  color: const Color(0xFFFF6B6B),
                  onTap: () => _filterHotDealsByCategory("Kitchenware"),
                  isSelected: _selectedCategory == "Kitchenware",
                ),
                CategoryItem(
                  icon: Icons.edit,
                  label: "Stationery",
                  color: const Color(0xFFFFA500),
                  onTap: () => _filterHotDealsByCategory("Stationery"),
                  isSelected: _selectedCategory == "Stationery",
                ),
                CategoryItem(
                  icon: Icons.more_horiz,
                  label: "More",
                  color: const Color(0xFF9370DB),
                  onTap: () => _navigateToCategory("All"),
                  isSelected: false, // "More" doesn't filter, it navigates
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Hot Deals Grid
          const SectionTitle(title: "Hot Deals"),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: itemsProvider.isLoadingFeatured
                ? const Center(child: CircularProgressIndicator())
                : itemsProvider.featuredItems.isEmpty
                    ? const Center(child: Text('No featured items available'))
                    : GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: itemsProvider.featuredItems.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.7,
                        ),
                        itemBuilder: (context, index) {
                          final item = itemsProvider.featuredItems[index];
                          return GestureDetector(
                            onTap: () {
                              // Add to recently viewed
                              itemsProvider.addToRecentlyViewed(item);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailPage(item: item),
                                ),
                              );
                            },
                            child: ProductCard(item: item),
                          );
                        },
                      ),
          ),

          // 🔹 Recently Viewed Scroll
          const SectionTitle(title: "Recently Viewed"),
          SizedBox(
            height: 230,
            child: itemsProvider.isLoadingRecent
                ? const Center(child: CircularProgressIndicator())
                : itemsProvider.recentlyViewed.isEmpty
                    ? const Center(child: Text('No recently viewed items'))
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: itemsProvider.recentlyViewed.length,
                        itemBuilder: (context, index) {
                          final item = itemsProvider.recentlyViewed[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: GestureDetector(
                              onTap: () {
                                itemsProvider.addToRecentlyViewed(item);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProductDetailPage(item: item),
                                  ),
                                );
                              },
                              child: ProductCard(item: item, width: 150),
                            ),
                          );
                        },
                      ),
          ),

        ],
      ),
    );
  }
}

// 🔹 Section Title Widget
class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// 🔹 Category Item Widget
class CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback? onTap;
  final bool isSelected;

  const CategoryItem({
    super.key,
    required this.icon,
    required this.label,
    this.color,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? const Color(0xFF29434E);
    final backgroundColor = isSelected
        ? (color ?? Colors.blueGrey).withOpacity(0.3)
        : (color ?? Colors.blueGrey).withOpacity(0.1);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: iconColor, width: 2)
                    : null,
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, size: 28, color: iconColor),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? iconColor : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🔹 Product Card Widget
class ProductCard extends StatefulWidget {
  final Product? product;
  final Item? item;
  final double width;

  const ProductCard({
    super.key,
    this.product,
    this.item,
    this.width = double.infinity,
  }) : assert(product != null || item != null, 'Either product or item must be provided');

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isInWishlist = false;
  bool _isLoadingWishlist = false;

  @override
  void initState() {
    super.initState();
    _checkWishlistStatus();
  }

  Future<void> _checkWishlistStatus() async {
    final item_id = widget.item?.item_id;
    if (item_id != null) {
      final wishlistProvider = Provider.of<WishlistProvider>(context, listen: false);
      final isInWishlist = await wishlistProvider.isItemInWishlist(item_id);
      if (mounted) {
        setState(() => _isInWishlist = isInWishlist);
      }
    }
  }

  Future<void> _toggleWishlist() async {
    final item_id = widget.item?.item_id;
    if (item_id == null) return;

    setState(() => _isLoadingWishlist = true);

    final wishlistProvider = Provider.of<WishlistProvider>(context, listen: false);
    final success = await wishlistProvider.toggleWishlistItem(item_id);

    if (success && mounted) {
      setState(() {
        _isInWishlist = !_isInWishlist;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isInWishlist
              ? 'Added to wishlist'
              : 'Removed from wishlist'),
        ),
      );
    }

    if (mounted) {
      setState(() => _isLoadingWishlist = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use item if provided, otherwise convert product
    final displayItem = widget.item ?? (widget.product != null ? null : null);
    final displayProduct = widget.product ?? (widget.item != null ? Product.fromItem(widget.item!) : null);

    if (displayProduct == null && displayItem == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: widget.width,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Product Image
          Container(
            height: 120,
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 120),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: displayItem != null
                  ? Image.network(
                      ImageUtils.getImageUrl(displayItem.image_url, width: 300, height: 120),
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 120,
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 120,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported, size: 40),
                        );
                      },
                    )
                  : Image.asset(
                      displayProduct!.image,
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 120,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported, size: 40),
                        );
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Text(
                  displayItem?.formattedPrice ?? displayProduct?.price ?? 'N/A',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF264653)),
                ),
                const Spacer(),
                // Wishlist Button
                if (widget.item != null)
                  IconButton(
                    icon: Icon(
                      _isInWishlist ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: _isInWishlist ? Colors.red : Colors.grey,
                    ),
                    onPressed: _isLoadingWishlist ? null : _toggleWishlist,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                else
                  const Icon(Icons.favorite_border, size: 16, color: Colors.grey),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              displayItem?.item_name ?? displayProduct?.title ?? 'Unknown Item',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 12, color: Colors.grey),
                const SizedBox(width: 2),
                Text(
                  displayItem != null ? 'Campus' : displayProduct?.location ?? 'Unknown',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 🔹 Product Detail Page
class ProductDetailPage extends StatelessWidget {
  final Product? product;
  final Item? item;

  const ProductDetailPage({super.key, this.product, this.item})
      : assert(product != null || item != null, 'Either product or item must be provided');

  @override
  Widget build(BuildContext context) {
    // Use item if provided, otherwise convert product
    final displayItem = item ?? (product != null ? null : null);
    final displayProduct = product ?? (item != null ? Product.fromItem(item!) : null);

    if (displayProduct == null && displayItem == null) {
      return const Scaffold(
        body: Center(child: Text('Product not found')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Product Details"),
        backgroundColor: const Color(0xFF264653),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🔹 Product Image
          Container(
            height: 200,
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.grey[100],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: displayItem != null
                  ? Image.network(
                      ImageUtils.getImageUrl(displayItem.image_url, width: 400, height: 200),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          height: 200,
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported, size: 60),
                        );
                      },
                    )
                  : displayProduct?.image != null
                      ? Image.asset(
                          displayProduct!.image,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 200,
                              color: Colors.grey[300],
                              child: const Icon(Icons.image_not_supported, size: 60),
                            );
                          },
                        )
                      : Container(
                          height: 200,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported, size: 60),
                        ),
            ),
          ),
          const SizedBox(height: 16),

          // 🔹 Title & Price
          Text(
            displayItem?.item_name ?? displayProduct?.title ?? 'Unknown Item',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            displayItem?.formattedPrice ?? displayProduct?.price ?? 'N/A',
            style: const TextStyle(fontSize: 18, color: Colors.green),
          ),

          const SizedBox(height: 16),

          // 🔹 Condition & Description
          Text(
            "Condition: ${displayItem?.condition == 'new' ? 'New' : 'Secondhand'}",
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            displayItem?.description ?? "Selling my item, in excellent condition. Reach out to me if you want to buy.",
            style: const TextStyle(fontSize: 14),
          ),

          const SizedBox(height: 24),

          // 🔹 Seller Info
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF264653),
                radius: 24,
                child: Text(
                  (displayItem?.seller_name ?? "Seller")[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayItem?.seller_name ?? "Seller",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    displayItem != null ? 'Campus' : displayProduct?.location ?? 'Unknown',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 🔹 Action Buttons
          Column(
            children: [
              // First Row: Message and Add to Cart Buttons
              Row(
                children: [
                  // Message Button
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        // Navigate to chat page with seller
                        if (displayItem != null) {
                          try {
                            // Fetch seller info from the new endpoint
                            final sellerInfo = await ItemsService.getItemSeller(displayItem!.item_id!);
                            final sellerId = sellerInfo['user_id'];
                            final sellerName = sellerInfo['seller_name'] ?? 'Seller';

                            if (sellerId != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ChatPage(
                                    item: displayItem!,
                                    sellerName: sellerName,
                                    sellerId: sellerId,
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to get seller info: $e')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.message),
                      label: const Text("Message"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF264653),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Add to Cart Icon Button
                  if (displayItem != null)
                    Consumer<CartProvider>(
                      builder: (context, cartProvider, child) {
                        final item_id = displayItem.item_id;
                        if (item_id == null) return const SizedBox.shrink();

                        final isInCart = cartProvider.isInCart(item_id);
                        return Container(
                          decoration: BoxDecoration(
                            color: isInCart ? Colors.red : const Color(0xFF264653),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: () {
                              if (isInCart) {
                                cartProvider.removeFromCart(item_id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${displayItem.item_name} removed from cart')),
                                );
                              } else {
                                cartProvider.addToCart(displayItem);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('${displayItem.item_name} added to cart')),
                                );
                              }
                            },
                            icon: Icon(
                              isInCart ? Icons.shopping_cart : Icons.add_shopping_cart,
                              color: Colors.white,
                            ),
                            tooltip: isInCart ? 'Remove from cart' : 'Add to cart',
                            padding: const EdgeInsets.all(12),
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              // Second Row: Icon Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 🔹 Reviews Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Recent Reviews",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  // Navigate to add review page
                  if (displayItem != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddReviewPage(item: displayItem!),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text("Add Review"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF264653),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.star_border, color: Colors.grey, size: 20),
                    const SizedBox(width: 4),
                    const Text(
                      "No reviews yet",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        // Navigate to view all reviews page
                        if (displayItem != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ViewAllReviewsPage(item: displayItem!),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      label: const Text("View All"),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF264653),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.reviews_outlined,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "No reviews yet",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Be the first to review this item!",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}