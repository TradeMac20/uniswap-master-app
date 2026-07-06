import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/auth_provider.dart';
import '../services/items_service.dart';
import '../services/categories_service.dart';
import '../services/api_service.dart';
import '../models/category.dart' as models;

class PostItemPage extends StatefulWidget {
  const PostItemPage({super.key});

  @override
  State<PostItemPage> createState() => _PostItemPageState();
}

class _PostItemPageState extends State<PostItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<models.Category> _categories = [];
  String? _selectedCategoryId;
  String? _selectedCondition;
  bool _isForDonation = false;
  File? _selectedImage;
  bool _isLoading = false;
  bool _isLoadingCategories = true;
  bool _isUploadingImage = false;

  final List<String> _conditions = ['new', 'secondhand'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      setState(() => _isLoadingCategories = true);
      _categories = await CategoriesService.getAllCategories();
    } catch (e) {
      debugPrint('Error loading categories: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load categories: $e')),
      );
    } finally {
      setState(() => _isLoadingCategories = false);
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _postItem() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    if (_selectedCondition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select the item condition')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?.userId;

      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Upload image to Google Drive if selected
      String? image_url;
      if (_selectedImage != null) {
        setState(() => _isUploadingImage = true);

        try {
          debugPrint('Starting image upload to Google Drive...');
          image_url = await ApiService.uploadImage(_selectedImage!);
          debugPrint('Image uploaded successfully: $image_url');

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Image uploaded successfully!')),
            );
          }
        } catch (uploadError) {
          debugPrint('Image upload failed: $uploadError');

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Image upload failed: $uploadError')),
            );
          }

          // Continue with item creation even if image upload fails
          // The item will be created without an image
        } finally {
          if (mounted) {
            setState(() => _isUploadingImage = false);
          }
        }
      }

      // Debug logging
      debugPrint('Posting item with data:');
      debugPrint('  userId: $userId');
      debugPrint('  item_name: ${_itemNameController.text.trim()}');
      debugPrint('  item_name length: ${_itemNameController.text.trim().length}');
      debugPrint('  category_id: ${_selectedCategoryId}');
      debugPrint('  item_price: ${_isForDonation ? '0' : _priceController.text.trim()}');
      debugPrint('  is_for_donation: $_isForDonation');
      debugPrint('  condition: $_selectedCondition');
      debugPrint('  description: ${_descriptionController.text.trim()}');
      debugPrint('  description length: ${_descriptionController.text.trim().length}');

      await ItemsService.createItem(
        userId: userId,
        item_name: _itemNameController.text.trim(),
        category_id: int.parse(_selectedCategoryId!),
        item_price: _isForDonation ? '0' : _priceController.text.trim(),
        is_for_donation: _isForDonation,
        condition: _selectedCondition, // This should be 'new' or 'secondhand'
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
        image_url: image_url,
        status: 'available', // Explicitly set status
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item posted successfully!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint('Error posting item: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post item: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Post New Item',
          style: TextStyle(
            color: Color(0xFF264653),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF264653)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Image Picker
            _buildImagePicker(),

            const SizedBox(height: 24),

            // Item Name
            _buildTextField(
              controller: _itemNameController,
              label: 'Item Name',
              hint: 'e.g., Gaming Headphones',
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter item name';
                }
                if (value.length < 3) {
                  return 'Item name must be at least 3 characters';
                }
                if (value.length > 100) {
                  return 'Item name must not exceed 100 characters';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Category Dropdown
            _buildCategoryDropdown(),

            const SizedBox(height: 16),

            // Condition Dropdown
            _buildConditionDropdown(),

            const SizedBox(height: 16),

            // Price Section
            _buildPriceSection(),

            const SizedBox(height: 16),

            // Description
            _buildTextField(
              controller: _descriptionController,
              label: 'Description (Optional)',
              hint: 'Describe your item...',
              maxLines: 4,
              validator: (value) {
                if (value != null && value.length > 1000) {
                  return 'Description must not exceed 1000 characters';
                }
                return null;
              },
            ),

            const SizedBox(height: 32),

            // Post Button
            ElevatedButton(
              onPressed: (_isLoading || _isUploadingImage) ? null : _postItem,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF264653),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: _isLoading || _isUploadingImage
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _isUploadingImage ? 'Uploading Image...' : 'Posting Item...',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    )
                  : const Text(
                      'Post Item',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: _selectedImage != null
          ? Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _selectedImage!,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
                // Upload progress overlay
                if (_isUploadingImage)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Uploading...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 20),
                      onPressed: _isUploadingImage ? null : () {
                        setState(() => _selectedImage = null);
                      },
                    ),
                  ),
                ),
              ],
            )
          : InkWell(
              onTap: _isUploadingImage ? null : _pickImage,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate,
                      size: 32,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Add Photo',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap to select from gallery',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF264653),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF264653)),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF264653),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: _isLoadingCategories
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('Loading categories...'),
                )
              : DropdownButton<String>(
                  value: _selectedCategoryId,
                  hint: const Text('Select a category'),
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: _categories.map((category) {
                    return DropdownMenuItem<String>(
                      value: category.category_id?.toString(),
                      child: Text(category.category_name ?? 'Unknown'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedCategoryId = value);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildConditionDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Condition',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF264653),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: DropdownButton<String>(
            value: _selectedCondition,
            hint: const Text('Select condition'),
            isExpanded: true,
            underline: const SizedBox(),
            items: _conditions.map((condition) {
              return DropdownMenuItem<String>(
                value: condition,
                child: Text(
                  condition == 'new' ? 'New' : 'Secondhand',
                  style: const TextStyle(fontSize: 16),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedCondition = value);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPriceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Price',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF264653),
          ),
        ),
        const SizedBox(height: 8),

        // Donation Toggle
        Row(
          children: [
            Checkbox(
              value: _isForDonation,
              onChanged: (value) {
                setState(() => _isForDonation = value ?? false);
              },
              activeColor: const Color(0xFF264653),
            ),
            const Text(
              'This is a donation (free)',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF264653),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Price Input (only show if not donation)
        if (!_isForDonation)
          TextFormField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Enter price (GHS)',
              prefixText: 'GHS ',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF264653)),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            validator: (value) {
              if (_isForDonation) return null;
              if (value == null || value.isEmpty) {
                return 'Please enter a price';
              }
              final price = double.tryParse(value);
              if (price == null || price <= 0) {
                return 'Please enter a valid price';
              }
              // Check for valid price format (up to 2 decimal places)
              final priceRegex = RegExp(r'^\d+(\.\d{1,2})?$');
              if (!priceRegex.hasMatch(value)) {
                return 'Price must be a valid number with up to 2 decimal places';
              }
              return null;
            },
          ),
      ],
    );
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}