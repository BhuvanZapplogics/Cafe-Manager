import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../shared/providers/menu_provider.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/category_filter.dart';
import 'add_edit_menu_item_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.menu),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              _showSearchDialog();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Filter
          CategoryFilter(
            selectedCategory: _selectedCategory,
            onCategoryChanged: (category) {
              setState(() {
                _selectedCategory = category;
              });
            },
          ),
          
          // Menu Items List
          Expanded(
            child: Consumer<MenuProvider>(
              builder: (context, menuProvider, child) {
                final menuItems = menuProvider.getFilteredMenuItems(
                  category: _selectedCategory == 'All' ? null : _selectedCategory,
                  searchQuery: _searchQuery,
                );

                if (menuItems.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
                  itemCount: menuItems.length,
                  itemBuilder: (context, index) {
                    final menuItem = menuItems[index];
                    return MenuItemCard(
                      menuItem: menuItem,
                      onTap: () => _editMenuItem(menuItem),
                      onToggleAvailability: () => _toggleAvailability(menuItem),
                      onDelete: () => _deleteMenuItem(menuItem),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addMenuItem,
        backgroundColor: AppColors.action,
        child: const Icon(Icons.add, color: AppColors.buttonText),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant_menu,
            size: ResponsiveUtils.getResponsiveIconSize(context) * 2.5,
            color: AppColors.textPrimary.withOpacity(0.5),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          Text(
            'No menu items yet',
            style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
              color: AppColors.textPrimary.withOpacity(0.7),
            ),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          Text(
            'Tap the + button to add your first menu item',
            style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
              color: AppColors.textPrimary.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _addMenuItem() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditMenuItemScreen(),
      ),
    );
  }

  void _editMenuItem(dynamic menuItem) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditMenuItemScreen(menuItem: menuItem),
      ),
    );
  }

  void _toggleAvailability(dynamic menuItem) {
    context.read<MenuProvider>().toggleAvailability(menuItem.id);
  }

  void _deleteMenuItem(dynamic menuItem) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Menu Item'),
        content: Text('Are you sure you want to delete "${menuItem.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<MenuProvider>().deleteMenuItem(menuItem.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Menu Items'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Enter item name...',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
              });
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
