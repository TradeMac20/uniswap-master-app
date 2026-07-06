import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/auth_provider.dart';
import '../services/user_service.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;
  bool _isLoadingData = true;
  String? _selectedGender;
  DateTime? _graduationDate;
  File? _profileImage;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadCurrentUserData();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _loadCurrentUserData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final user = authProvider.user;

        if (user != null) {
          _firstNameController.text = user.firstName ?? '';
          _lastNameController.text = user.lastName ?? '';
          _emailController.text = user.email ?? '';
          _phoneController.text = user.phone ?? '';

          // Normalize gender value to match dropdown items
          if (user.gender != null && user.gender!.isNotEmpty) {
            final normalizedGender = user.gender!.toLowerCase();
            // Ensure it matches our dropdown values
            if (['male', 'female', 'other'].contains(normalizedGender)) {
              _selectedGender = normalizedGender;
            } else {
              _selectedGender = null; // Reset if invalid
            }
          } else {
            _selectedGender = null;
          }

          _graduationDate = user.graduationDate != null
              ? DateTime.tryParse(user.graduationDate!)
              : null;
        }

        // Mark data loading as complete
        setState(() => _isLoadingData = false);
      }
    });
  }

  Future<void> _saveProfile() async {
    // Use comprehensive validation
    if (!_validateForm()) {
      return;
    }

    // Check if user data is loaded
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User data not available. Please try again.')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageUrl;

      // Upload image first if selected
      if (_profileImage != null) {
        try {
          imageUrl = await ApiService.uploadImage(_profileImage!);
        } catch (imageError) {
          // Don't fail the entire update if image upload fails
          debugPrint('Image upload failed: $imageError');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated but image upload failed')),
            );
          }
        }
      }

      // Prepare update data with safe null handling
      final updateData = <String, dynamic>{};

      final firstName = _firstNameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final email = _emailController.text.trim();
      final phone = _phoneController.text.trim();

      if (firstName.isNotEmpty) updateData['first_name'] = firstName;
      if (lastName.isNotEmpty) updateData['last_name'] = lastName;
      if (email.isNotEmpty) updateData['email'] = email;
      if (phone.isNotEmpty) updateData['phone'] = phone;

      if (_selectedGender != null && _selectedGender!.isNotEmpty) {
        updateData['gender'] = _selectedGender;
      }

      if (_graduationDate != null) {
        updateData['graduation_date'] = _graduationDate!.toIso8601String().split('T')[0];
      }

      if (imageUrl != null && imageUrl.isNotEmpty) {
        updateData['profile_image_url'] = imageUrl;
      }

      // Ensure we have at least some data to update
      if (updateData.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No changes to save')),
          );
        }
        return;
      }

      final updatedUserData = await UserService.updateProfile(updateData);

      // Update the user in auth provider
      final updatedUser = User.fromJson(updatedUserData);
      authProvider.updateUser(updatedUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint('Profile update error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _selectGraduationDate() async {
    try {
      final now = DateTime.now();
      final initialDate = _graduationDate ?? (now.year >= 2020 ? now : DateTime(2020, 1, 1));

      final picked = await showDatePicker(
        context: context,
        initialDate: initialDate,
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      );

      if (picked != null && mounted) {
        setState(() => _graduationDate = picked);
      }
    } catch (e) {
      debugPrint('Date picker error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to open date picker')),
        );
      }
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);

        // Check file size (limit to 5MB)
        final fileSize = await file.length();
        if (fileSize > 5 * 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Image size must be less than 5MB')),
            );
          }
          return;
        }

        setState(() => _profileImage = file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: ${e.toString()}')),
        );
      }
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_profileImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.of(context).pop();
                  setState(() => _profileImage = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  // Reset form to original values
  void _resetForm() {
    if (mounted) {
      _loadCurrentUserData(); // Reload original data
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Form reset to original values')),
      );
    }
  }

  // Clear all form data
  void _clearForm() {
    setState(() {
      _firstNameController.clear();
      _lastNameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _selectedGender = null;
      _graduationDate = null;
      _profileImage = null;
    });
  }

  // Comprehensive form validation
  bool _validateForm() {
    if (!_formKey.currentState!.validate()) {
      return false;
    }

    // Additional custom validation
    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('First name and last name are required')),
        );
      }
      return false;
    }

    if (email.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email address is required')),
        );
      }
      return false;
    }

    // Validate gender value if provided
    if (_selectedGender != null && !['male', 'female', 'other'].contains(_selectedGender)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a valid gender option')),
        );
      }
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF264653),
        foregroundColor: Colors.white,
        title: const Text('Edit Profile'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading || _isLoadingData ? null : _resetForm,
            tooltip: 'Reset Form',
          ),
          TextButton(
            onPressed: _isLoading || _isLoadingData ? null : _saveProfile,
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ],
      ),
      body: _isLoadingData
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Loading profile data...',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Profile Picture Section
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF264653),
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 57,
                      backgroundColor: Colors.transparent,
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : null,
                      child: _profileImage == null
                          ? const Icon(
                              Icons.person,
                              size: 60,
                              color: Color(0xFF264653),
                            )
                          : null,
                      onBackgroundImageError: _profileImage != null
                          ? (exception, stackTrace) {
                              // Handle image loading errors
                              debugPrint('Failed to load profile image: $exception');
                              setState(() => _profileImage = null);
                            }
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showImagePickerOptions,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFF264653),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Personal Information Section
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF264653),
              ),
            ),
            const SizedBox(height: 16),

            // First Name
            TextFormField(
              controller: _firstNameController,
              decoration: const InputDecoration(
                labelText: 'First Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your first name';
                }
                final name = value.trim();
                if (name.length < 2) {
                  return 'First name must be at least 2 characters';
                }
                if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(name)) {
                  return 'First name can only contain letters and spaces';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Last Name
            TextFormField(
              controller: _lastNameController,
              decoration: const InputDecoration(
                labelText: 'Last Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your last name';
                }
                final name = value.trim();
                if (name.length < 2) {
                  return 'Last name must be at least 2 characters';
                }
                if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(name)) {
                  return 'Last name can only contain letters and spaces';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Email
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your email';
                }
                final email = value.trim();
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
                  return 'Please enter a valid email address';
                }
                // Additional validation for common email issues
                if (email.contains(' ')) {
                  return 'Email address cannot contain spaces';
                }
                if (email.length < 5) {
                  return 'Email address is too short';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Phone
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  // Basic phone number validation (allows international format)
                  final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,15}$');
                  if (!phoneRegex.hasMatch(value.trim())) {
                    return 'Please enter a valid phone number';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // Academic Information Section
            const Text(
              'Academic Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF264653),
              ),
            ),
            const SizedBox(height: 16),

            // Gender
            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: const InputDecoration(
                labelText: 'Gender',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.people),
              ),
              items: const [
                DropdownMenuItem(value: 'male', child: Text('Male')),
                DropdownMenuItem(value: 'female', child: Text('Female')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (value) {
                setState(() => _selectedGender = value);
              },
              validator: (value) {
                // Allow empty/null values for optional field
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Graduation Date
            InkWell(
              onTap: _selectGraduationDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Expected Graduation',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _graduationDate != null
                      ? '${_graduationDate!.day}/${_graduationDate!.month}/${_graduationDate!.year}'
                      : 'Select graduation date',
                  style: TextStyle(
                    color: _graduationDate != null ? Colors.black : Colors.grey,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF264653),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Save Changes',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}