import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/bottom_action_button.dart';
import '../../../core/database/models/menu_item.dart';
import '../../../core/database/hive_service.dart';
import '../../../shared/providers/menu_provider.dart';
import '../../../shared/providers/app_provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class AddEditMenuItemScreen extends StatefulWidget {
  final MenuItem? menuItem;

  const AddEditMenuItemScreen({super.key, this.menuItem});

  @override
  State<AddEditMenuItemScreen> createState() => _AddEditMenuItemScreenState();
}

class _AddEditMenuItemScreenState extends State<AddEditMenuItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  
  String _selectedCategory = 'Drinks';
  String _selectedUnit = 'kg';
  bool _isAvailable = true;
  bool _isVeg = true;
  String? _selectedImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  final List<String> _units = ['kg', 'grams', 'liters', 'ml', 'pieces', 'bottles', 'packets', 'cans'];

  @override
  void initState() {
    super.initState();
    
    // Ensure Hive database is properly initialized
    _ensureDatabaseInitialized();
    
    if (widget.menuItem != null) {
      _nameController.text = widget.menuItem!.name;
      _descriptionController.text = widget.menuItem!.description ?? '';
      _priceController.text = widget.menuItem!.price.toString();
      _quantityController.text = widget.menuItem!.quantity.toString();
      _selectedCategory = widget.menuItem!.category;
      _selectedUnit = widget.menuItem!.unit;
      _isAvailable = widget.menuItem!.isAvailable;
      _isVeg = widget.menuItem!.isVeg;
      _selectedImagePath = widget.menuItem!.imagePath;
    }
  }

  Future<void> _ensureDatabaseInitialized() async {
    try {
      // Ensure Hive boxes are open and ready
      await HiveService.initialize();
    } catch (e) {
      debugPrint('Error ensuring database initialization: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _buildMobileLayout(),
      tablet: _buildTabletLayout(),
      desktop: _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.menuItem == null ? 'Add Menu Item' : 'Edit Menu Item',
          style: ResponsiveTextStyles.getHeadlineStyle(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
          child: ResponsiveWidgets.responsiveColumn(
            context: context,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInformation(),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
              _buildImageSection(),
              // Add bottom padding to ensure content is not covered by bottom button
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 2),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomSaveButton(),
    );
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.menuItem == null ? 'Add Menu Item' : 'Edit Menu Item',
          style: ResponsiveTextStyles.getHeadlineStyle(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
          child: ResponsiveWidgets.responsiveColumn(
            context: context,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInformation(),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
              _buildImageSection(),
              // Add bottom padding to ensure content is not covered by bottom button
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 2),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomSaveButton(),
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.menuItem == null ? 'Add Menu Item' : 'Edit Menu Item',
          style: ResponsiveTextStyles.getHeadlineStyle(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 800),
            child: SingleChildScrollView(
              padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
              child: ResponsiveWidgets.responsiveColumn(
                context: context,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBasicInformation(),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                  _buildImageSection(),
                  // Add bottom padding to ensure content is not covered by bottom button
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 2),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomSaveButton(),
    );
  }

  Widget _buildBottomSaveButton() {
    return BottomActionButton(
      onPressed: _saveMenuItem,
      text: widget.menuItem == null ? 'Add Item' : 'Update Item',
      icon: widget.menuItem == null ? Icons.add : Icons.save,
    );
  }

  Widget _buildImageSection() {
    return ResponsiveWidgets.responsiveCard(
      context: context,
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Icon
          ResponsiveWidgets.responsiveRow(
            context: context,
            children: [
              Icon(
                Icons.image,
                color: AppColors.primary,
                size: ResponsiveUtils.getResponsiveIconSize(context),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
              Expanded(
                child: Text(
                  'Item Image',
                  style: ResponsiveTextStyles.getHeadlineStyle(context).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          
          // Image Display/Picker
          Center(
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: ResponsiveUtils.isDesktop(context) ? 300 : 200,
                height: ResponsiveUtils.isDesktop(context) ? 300 : 200,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.3),
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: _selectedImagePath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(_selectedImagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildImagePlaceholder();
                          },
                        ),
                      )
                    : _buildImagePlaceholder(),
              ),
            ),
          ),
          
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          
          // Image Actions
          ResponsiveWidgets.responsiveRow(
            context: context,
            children: [
              Expanded(
                child: ResponsiveWidgets.responsiveButton(
                  context: context,
                  onPressed: () => _pickImage(ImageSource.camera),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.buttonText,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt,
                        size: ResponsiveUtils.getResponsiveIconSize(context),
                      ),
                      SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                      Text(
                        'Camera',
                        style: ResponsiveTextStyles.getButtonStyle(context).copyWith(
                          color: AppColors.buttonText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
              Expanded(
                child: ResponsiveWidgets.responsiveButton(
                  context: context,
                  onPressed: () => _pickImage(ImageSource.gallery),
                  backgroundColor: AppColors.info,
                  foregroundColor: AppColors.buttonText,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.photo_library,
                        size: ResponsiveUtils.getResponsiveIconSize(context),
                      ),
                      SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                      Text(
                        'Gallery',
                        style: ResponsiveTextStyles.getButtonStyle(context).copyWith(
                          color: AppColors.buttonText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          
          if (_selectedImagePath != null) ...[
            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
            ResponsiveWidgets.responsiveButton(
              context: context,
              onPressed: _removeImage,
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.buttonText,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.delete,
                    size: ResponsiveUtils.getResponsiveIconSize(context),
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                  Text(
                    'Remove Image',
                    style: ResponsiveTextStyles.getButtonStyle(context).copyWith(
                      color: AppColors.buttonText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo,
          size: ResponsiveUtils.getResponsiveIconSize(context) * 2,
          color: AppColors.primary.withOpacity(0.5),
        ),
        SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
        Text(
          'Tap to add image',
          style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
            color: AppColors.textPrimary.withOpacity(0.6),
          ),
        ),
        Text(
          'or use buttons below',
          style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
            color: AppColors.textPrimary.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Future<void> _pickImage([ImageSource? source]) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source ?? ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImagePath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImagePath = null;
    });
  }



    Widget _buildBasicInformation() {
    return ResponsiveWidgets.responsiveCard(
      context: context,
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Icon
          ResponsiveWidgets.responsiveRow(
            context: context,
            children: [
              Icon(
                Icons.restaurant_menu,
                color: AppColors.primary,
                size: ResponsiveUtils.getResponsiveIconSize(context),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
              Expanded(
                child: Text(
                  'Item Information',
                  style: ResponsiveTextStyles.getHeadlineStyle(context).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          
          // Responsive Form Fields
          _buildResponsiveFormFields(),
        ],
      ),
    );
  }

  Widget _buildResponsiveFormFields() {
    if (ResponsiveUtils.isDesktop(context)) {
      // Desktop: Two-column layout
      return ResponsiveWidgets.responsiveRow(
        context: context,
        children: [
          Expanded(
            child: ResponsiveWidgets.responsiveColumn(
              context: context,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNameField(),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                _buildDescriptionField(),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                _buildPriceField(),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                _buildQuantityField(),
              ],
            ),
          ),
          SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
          Expanded(
            child: ResponsiveWidgets.responsiveColumn(
              context: context,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCategoryField(),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                _buildUnitField(),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                _buildVegNonVegField(),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                _buildAvailabilityField(),
              ],
            ),
          ),
        ],
      );
    } else {
      // Mobile/Tablet: Single column layout
      return ResponsiveWidgets.responsiveColumn(
        context: context,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNameField(),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          _buildDescriptionField(),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          _buildPriceField(),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          _buildQuantityField(),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          _buildCategoryField(),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          _buildUnitField(),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          _buildVegNonVegField(),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          _buildAvailabilityField(),
        ],
      );
    }
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: InputDecoration(
        labelText: 'Item Name',
        hintText: 'e.g., Sugar, Milk, Coffee Beans',
        contentPadding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
        prefixIcon: Icon(
          Icons.edit,
          size: ResponsiveUtils.getResponsiveIconSize(context),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter item name';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: InputDecoration(
        labelText: 'Description (Optional)',
        hintText: 'Brief description of the item',
        contentPadding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
        prefixIcon: Icon(
          Icons.description,
          size: ResponsiveUtils.getResponsiveIconSize(context),
        ),
      ),
      maxLines: ResponsiveUtils.isMobile(context) ? 3 : 4,
    );
  }

  Widget _buildPriceField() {
    return TextFormField(
      controller: _priceController,
      decoration: InputDecoration(
        labelText: 'Price',
        hintText: '0.00',
        contentPadding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
        prefixIcon: Padding(
          padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context) * 0.75),
          child: Text(
            context.watch<AppProvider>().currency,
            style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
              fontSize: ResponsiveTextStyles.getBodyStyle(context).fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter price';
        }
        if (double.tryParse(value) == null) {
          return 'Please enter a valid price';
        }
        return null;
      },
    );
  }

  Widget _buildQuantityField() {
    return TextFormField(
      controller: _quantityController,
      decoration: InputDecoration(
        labelText: 'Quantity',
        hintText: '0.0',
        contentPadding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
        prefixIcon: Icon(
          Icons.scale,
          size: ResponsiveUtils.getResponsiveIconSize(context),
        ),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter quantity';
        }
        if (double.tryParse(value) == null) {
          return 'Please enter a valid quantity';
        }
        return null;
      },
    );
  }

  Widget _buildCategoryField() {
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      decoration: InputDecoration(
        labelText: 'Category',
        contentPadding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
        prefixIcon: Icon(
          Icons.category,
          size: ResponsiveUtils.getResponsiveIconSize(context),
        ),
      ),
      items: [
        'Ingredients',
        'Drinks',
        'Snacks',
        'Mains',
        'Desserts',
        'Other',
      ].map((category) => DropdownMenuItem(
        value: category,
        child: Text(category),
      )).toList(),
      onChanged: (value) {
        setState(() {
          _selectedCategory = value!;
        });
      },
    );
  }

  Widget _buildUnitField() {
    return DropdownButtonFormField<String>(
      value: _selectedUnit,
      decoration: InputDecoration(
        labelText: 'Unit',
        contentPadding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
        prefixIcon: Icon(
          Icons.straighten,
          size: ResponsiveUtils.getResponsiveIconSize(context),
        ),
      ),
      items: _units.map((unit) => DropdownMenuItem(
        value: unit,
        child: Text(unit),
      )).toList(),
      onChanged: (value) {
        setState(() {
          _selectedUnit = value!;
        });
      },
    );
  }

  Widget _buildAvailabilityField() {
    return ResponsiveWidgets.responsiveCard(
      context: context,
      color: AppColors.background,
      child: SwitchListTile(
        title: Text(
          'Available',
          style: ResponsiveTextStyles.getBodyStyle(context),
        ),
        subtitle: Text(
          'Enable this item for ordering',
          style: ResponsiveTextStyles.getCaptionStyle(context),
        ),
        value: _isAvailable,
        onChanged: (value) {
          setState(() {
            _isAvailable = value;
          });
        },
      ),
    );
  }

  Widget _buildVegNonVegField() {
    return ResponsiveWidgets.responsiveCard(
      context: context,
      color: AppColors.background,
      child: SwitchListTile(
        title: Text(
          'Vegetarian',
          style: ResponsiveTextStyles.getBodyStyle(context),
        ),
        subtitle: Text(
          _isVeg ? 'This item is vegetarian' : 'This item contains non-vegetarian ingredients',
          style: ResponsiveTextStyles.getCaptionStyle(context),
        ),
        value: _isVeg,
        onChanged: (value) {
          setState(() {
            _isVeg = value;
          });
        },
        secondary: Icon(
          _isVeg ? Icons.eco : Icons.restaurant,
          color: _isVeg ? Colors.green : Colors.orange,
          size: ResponsiveUtils.getResponsiveIconSize(context),
        ),
      ),
    );
  }

  void _saveMenuItem() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final menuProvider = context.read<MenuProvider>();

      if (widget.menuItem == null) {
        // Create new menu item
        await menuProvider.addMenuItem(
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
          price: double.parse(_priceController.text),
          category: _selectedCategory,
          isAvailable: _isAvailable,
          quantity: double.parse(_quantityController.text),
          unit: _selectedUnit,
          isVeg: _isVeg,
          imagePath: _selectedImagePath,
        );
      } else {
        // Update existing menu item
        await menuProvider.updateMenuItem(
          id: widget.menuItem!.id,
          name: _nameController.text.trim(),
          description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
          price: double.parse(_priceController.text),
          category: _selectedCategory,
          isAvailable: _isAvailable,
          quantity: double.parse(_quantityController.text),
          unit: _selectedUnit,
          isVeg: _isVeg,
          imagePath: _selectedImagePath,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.menuItem == null 
              ? 'Menu item added successfully!' 
              : 'Menu item updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
