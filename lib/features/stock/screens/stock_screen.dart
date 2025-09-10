import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../shared/providers/stock_provider.dart';
import '../../../shared/providers/menu_provider.dart';
import '../../menu/screens/add_edit_menu_item_screen.dart';
import '../../../shared/providers/order_provider.dart';
import '../../../shared/providers/app_provider.dart';
import '../../../core/database/hive_service.dart';
import '../../../shared/providers/recipe_provider.dart';
import 'dart:io';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _buildMobileLayout(),
      tablet: _buildTabletLayout(),
      desktop: _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: Text(
            AppStrings.stock,
            style: ResponsiveTextStyles.getHeadlineStyle(context),
          ),
          actions: const [],
        ),
        body: _buildContent(context),
      ),
    );
  }

  Widget _buildTabletLayout() {
    return Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: Text(
            AppStrings.stock,
            style: ResponsiveTextStyles.getHeadlineStyle(context),
          ),
          actions: const [],
        ),
        body: _buildContent(context),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Builder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: Text(
            AppStrings.stock,
            style: ResponsiveTextStyles.getHeadlineStyle(context),
          ),
          actions: [
            // Test button for debugging stock reduction
            IconButton(
              onPressed: () async {
                print('🧪 Testing stock reduction...');
                await Provider.of<OrderProvider>(context, listen: false).testStockReduction();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🧪 Stock reduction test completed - check console logs'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.science),
              tooltip: 'Test Stock Reduction',
            ),
            // Test button for Hive serialization
            IconButton(
              onPressed: () async {
                print('💾 Testing Hive serialization...');
                await Provider.of<OrderProvider>(context, listen: false).testHiveSerialization();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('💾 Hive serialization test completed - check console logs'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.storage),
              tooltip: 'Test Hive Serialization',
            ),
            // Nuclear reset button
            IconButton(
              onPressed: () async {
                print('🧨 Nuclear reset - clearing all data...');
                await HiveService.nuclearReset();
                await HiveService.initialize();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🧨 Nuclear reset completed - all data cleared'),
                    duration: Duration(seconds: 3),
                  ),
                );
              },
              icon: const Icon(Icons.delete_forever),
              tooltip: 'Nuclear Reset (Clear All Data)',
            ),
            // Comprehensive Hive test button
            IconButton(
              onPressed: () async {
                print('🔬 Comprehensive Hive test...');
                await Provider.of<OrderProvider>(context, listen: false).comprehensiveHiveTest();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🔬 Comprehensive Hive test completed - check console logs'),
                    duration: Duration(seconds: 3),
                  ),
                );
              },
              icon: const Icon(Icons.science_outlined),
              tooltip: 'Comprehensive Hive Test',
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: _buildContent(context),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        final stockItems = menuProvider.getStockItems();
        
        print('=== STOCK SCREEN REFRESH ===');
        print('Timestamp: ${DateTime.now()}');
        print('MenuProvider hash: ${menuProvider.hashCode}');
        print('Stock items count: ${stockItems.length}');
        for (final item in stockItems) {
          print('Item: ${item.name} (ID: ${item.id}) - Quantity: ${item.quantity} ${item.unit}');
        }
        print('=== STOCK SCREEN REFRESH END ===');

        if (stockItems.isEmpty) {
          return _buildEmptyState(context);
        }

        return SingleChildScrollView(
          padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
          child: ResponsiveWidgets.responsiveColumn(
            context: context,
            children: [
              // Stock Summary Card
              _buildStockSummaryCard(context, stockItems),
              
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 1.5),
              
              // Stock Items List
              _buildStockItemsList(context, stockItems),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStockSummaryCard(BuildContext context, List<dynamic> stockItems) {
    final totalItems = stockItems.length;
    final lowStockItems = stockItems.where((item) => item.isLowStock).length;
    final inStockItems = totalItems - lowStockItems;

    return ResponsiveWidgets.responsiveCard(
      context: context,
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          ResponsiveWidgets.responsiveRow(
            context: context,
            children: [
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.inventory,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
              Text(
                'Stock Overview',
                style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          
          // Summary Items
          ResponsiveWidgets.responsiveRow(
            context: context,
            children: [
              Expanded(
                child: _buildSummaryItem(
                  context,
                  'Total Items',
                  '$totalItems',
                  Icons.category,
                  AppColors.info,
                ),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
              Expanded(
                child: _buildSummaryItem(
                  context,
                  'In Stock',
                  '$inStockItems',
                  Icons.check_circle,
                  AppColors.success,
                ),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
              Expanded(
                child: _buildSummaryItem(
                  context,
                  'Low Stock',
                  '$lowStockItems',
                  Icons.warning,
                  lowStockItems > 0 ? AppColors.warning : AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context)),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          Text(
            value,
            style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2),
          Text(
            title,
            style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
              color: AppColors.textPrimary.withOpacity(0.8),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStockItemsList(BuildContext context, List<dynamic> stockItems) {
    return ResponsiveWidgets.responsiveCard(
      context: context,
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ResponsiveWidgets.responsiveRow(
            context: context,
            children: [
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.list_alt,
                  color: AppColors.primary,
                  size: ResponsiveUtils.getResponsiveIconSize(context),
                ),
              ),
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
              Expanded(
                child: Text(
                  'Stock Items (${stockItems.length})',
                  style: ResponsiveTextStyles.getHeadlineStyle(context).copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          
          ...stockItems.map((item) => _buildStockItemCard(context, item)).toList(),
        ],
      ),
    );
  }

  Widget _buildStockItemCard(BuildContext context, dynamic item) {
    final isLowStock = item.isLowStock;
    
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveUtils.getResponsiveSpacing(context)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: isLowStock ? AppColors.warning.withOpacity(0.3) : AppColors.primary.withOpacity(0.1),
          width: isLowStock ? 2 : 1,
        ),
      ),
      child: ResponsiveUtils.isMobile(context) 
        ? _buildMobileStockCard(context, item, isLowStock)
        : _buildDesktopStockCard(context, item, isLowStock),
    );
  }

  Widget _buildStockIcon(BuildContext context, bool isLowStock) {
    return Container(
      color: isLowStock ? AppColors.warning.withOpacity(0.1) : AppColors.primary.withOpacity(0.05),
      child: Center(
        child: Icon(
          Icons.inventory_2,
          color: isLowStock ? AppColors.warning : AppColors.primary,
          size: ResponsiveUtils.getResponsiveIconSize(context) * 0.8,
        ),
      ),
    );
  }

  Widget _buildDetailItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context) * 0.75),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: color,
            size: 16,
          ),
          SizedBox(width: 8),
          Expanded(
            child: ResponsiveWidgets.responsiveColumn(
              context: context,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
                    color: AppColors.textPrimary.withOpacity(0.7),
                    fontSize: 10,
                  ),
                ),
                Text(
                  value,
                  style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileStockCard(BuildContext context, dynamic item, bool isLowStock) {
    return Padding(
      padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context)),
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          ResponsiveWidgets.responsiveRow(
            context: context,
            children: [
              // Item Image/Icon with Status
              Container(
                width: ResponsiveUtils.isDesktop(context) ? 80 : 60,
                height: ResponsiveUtils.isDesktop(context) ? 80 : 60,
                decoration: BoxDecoration(
                  color: isLowStock ? AppColors.warning.withOpacity(0.15) : AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isLowStock ? AppColors.warning.withOpacity(0.3) : AppColors.primary.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: item.imagePath != null
                      ? Image.file(
                          File(item.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildStockIcon(context, isLowStock);
                          },
                        )
                      : _buildStockIcon(context, isLowStock),
                ),
              ),
              
              SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
              
              // Item Name and Status
              Expanded(
                child: ResponsiveWidgets.responsiveColumn(
                  context: context,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.25),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isLowStock ? AppColors.warning.withOpacity(0.2) : AppColors.success.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isLowStock ? 'Low Stock' : 'In Stock',
                            style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
                              color: isLowStock ? AppColors.warning : AppColors.success,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        if (isLowStock) ...[
                          SizedBox(width: 8),
                          Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.warning,
                            size: 16,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              
              // Edit Button
              Container(
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  onPressed: () => _editStockItem(context, item),
                  tooltip: 'Edit Stock Item',
                ),
              ),
            ],
          ),
          
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          
          // Stock Details Grid
          Container(
            padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context)),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                // Quantity and Price Row
                ResponsiveWidgets.responsiveRow(
                  context: context,
                  children: [
                    Expanded(
                      child: _buildDetailItem(
                        context,
                        'Quantity',
                        '${item.quantity} ${item.unit}',
                        Icons.scale,
                        isLowStock ? AppColors.warning : AppColors.info,
                      ),
                    ),
                    SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
                    Expanded(
                      child: _buildDetailItem(
                        context,
                        'Price',
                        CurrencyFormatter.format(item.price, context.read<AppProvider>().currency),
                        Icons.attach_money,
                        AppColors.success,
                      ),
                    ),
                  ],
                ),
                
                if (item.category != null && item.category.isNotEmpty) ...[
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                  _buildDetailItem(
                    context,
                    'Category',
                    item.category,
                    Icons.category,
                    AppColors.secondary,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopStockCard(BuildContext context, dynamic item, bool isLowStock) {
    return Padding(
      padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context)),
      child: ResponsiveWidgets.responsiveRow(
        context: context,
        children: [
          // Item Image/Icon with Status
          Container(
            width: ResponsiveUtils.isDesktop(context) ? 80 : 60,
            height: ResponsiveUtils.isDesktop(context) ? 80 : 60,
            decoration: BoxDecoration(
              color: isLowStock ? AppColors.warning.withOpacity(0.15) : AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isLowStock ? AppColors.warning.withOpacity(0.3) : AppColors.primary.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: item.imagePath != null
                  ? Image.file(
                      File(item.imagePath!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildStockIcon(context, isLowStock);
                      },
                    )
                  : _buildStockIcon(context, isLowStock),
            ),
          ),
          
          SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
          
          // Item Name and Status
          Expanded(
            flex: 2,
            child: ResponsiveWidgets.responsiveColumn(
              context: context,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.25),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isLowStock ? AppColors.warning.withOpacity(0.2) : AppColors.success.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isLowStock ? 'Low Stock' : 'In Stock',
                        style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
                          color: isLowStock ? AppColors.warning : AppColors.success,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    if (isLowStock) ...[
                      SizedBox(width: 8),
                      Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.warning,
                        size: 16,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          
          // Stock Details
          Expanded(
            flex: 3,
            child: ResponsiveWidgets.responsiveRow(
              context: context,
              children: [
                Expanded(
                  child: _buildDetailItem(
                    context,
                    'Quantity',
                    '${item.quantity} ${item.unit}',
                    Icons.scale,
                    isLowStock ? AppColors.warning : AppColors.info,
                  ),
                ),
                SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
                Expanded(
                  child: _buildDetailItem(
                    context,
                    'Price',
                    CurrencyFormatter.format(item.price, context.read<AppProvider>().currency),
                    Icons.attach_money,
                    AppColors.success,
                  ),
                ),
                if (item.category != null && item.category.isNotEmpty) ...[
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
                  Expanded(
                    child: _buildDetailItem(
                      context,
                      'Category',
                      item.category,
                      Icons.category,
                      AppColors.secondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Action Button
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: Icon(
                Icons.edit_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              onPressed: () => _editStockItem(context, item),
              tooltip: 'Edit Stock Item',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: ResponsiveUtils.getResponsiveIconSize(context) * 3,
            color: AppColors.textPrimary.withOpacity(0.5),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          Text(
            'No stock items yet',
            style: ResponsiveTextStyles.getHeadlineStyle(context).copyWith(
              color: AppColors.textPrimary.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          Text(
            'Add your first stock item to start managing inventory',
            style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
              color: AppColors.textPrimary.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 1.5),
          Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: ResponsiveUtils.isMobile(context) 
                  ? MediaQuery.of(context).size.width * 0.6 
                  : 300,
              ),
              child: ResponsiveWidgets.responsiveButton(
                context: context,
                onPressed: () => _navigateToAddMenuItem(context),
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.buttonText,
                child: ResponsiveWidgets.responsiveRow(
                  context: context,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add,
                      size: ResponsiveUtils.getResponsiveIconSize(context),
                    ),
                    SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                    Text(
                      'Add Stock Item',
                      style: ResponsiveTextStyles.getButtonStyle(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToAddMenuItem(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditMenuItemScreen(),
      ),
    );
  }

  void _editStockItem(BuildContext context, dynamic item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditMenuItemScreen(menuItem: item),
      ),
    );
  }

  void _clearAllStockData(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear All Stock Data'),
          content: const Text('Are you sure you want to clear all stock data? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Clear'),
              onPressed: () {
                Provider.of<StockProvider>(context, listen: false).clearAllStock();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _forceReload(BuildContext context) {
    print('=== STOCK SCREEN FORCE RELOAD ===');
    print('Timestamp: ${DateTime.now()}');
    print('Calling MenuProvider.initialize()');
    
    Provider.of<MenuProvider>(context, listen: false).initialize();
    
    print('✅ MenuProvider.initialize() called');
    print('✅ Stock screen refreshed');
    print('=== STOCK SCREEN FORCE RELOAD COMPLETE ===');
  }

  void _nuclearReset(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Nuclear Reset'),
          content: const Text('This action will delete all database files and reset the app to its default state. This cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Reset'),
              onPressed: () {
                Provider.of<StockProvider>(context, listen: false).nuclearReset();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _debugStockReduction(BuildContext context) {
    print('=== DEBUG STOCK REDUCTION ===');
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    final stockItems = menuProvider.getStockItems();
    
    if (stockItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No stock items to reduce'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    
    // Reduce first stock item by 1 for testing
    final firstItem = stockItems.first;
    final newQuantity = (firstItem.quantity - 1).clamp(0.0, double.infinity);
    
    print('Reducing ${firstItem.name} from ${firstItem.quantity} to $newQuantity');
    
    menuProvider.updateStockQuantity(firstItem.id, newQuantity);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reduced ${firstItem.name} by 1 unit'),
        backgroundColor: Colors.green,
      ),
    );
    
    print('=== DEBUG STOCK REDUCTION COMPLETE ===');
  }

  void _testOrderCreation(BuildContext context) {
    print('=== TEST ORDER CREATION ===');
    
    // Use the OrderProvider's test method
    Provider.of<OrderProvider>(context, listen: false).testStockReduction();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Test order created and marked as paid. Check console for details.'),
        backgroundColor: Colors.green,
      ),
    );
    
    print('=== TEST ORDER CREATION COMPLETE ===');
  }

  void _testHiveSerialization(BuildContext context) {
    print('=== TEST HIVE SERIALIZATION ===');
    
    // Test MenuProvider serialization
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    final stockItems = menuProvider.getStockItems();

    if (stockItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No stock items to test serialization'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final firstItem = stockItems.first;
    final newQuantity = (firstItem.quantity + 1).clamp(0.0, double.infinity); // Increase quantity for testing

    print('Testing MenuProvider serialization for ${firstItem.name} (ID: ${firstItem.id})');
    print('Original Quantity: ${firstItem.quantity}');
    print('New Quantity: $newQuantity');

    menuProvider.updateStockQuantity(firstItem.id, newQuantity);

    final updatedItem = menuProvider.getMenuItemById(firstItem.id);

    if (updatedItem != null && updatedItem.quantity == newQuantity) {
      print('✅ MenuProvider serialization test successful!');
    } else {
      print('❌ MenuProvider serialization test failed.');
    }
    
    // Test OrderProvider serialization
    print('Testing OrderProvider serialization...');
    Provider.of<OrderProvider>(context, listen: false).testHiveSerialization();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hive serialization tests completed. Check console for details.'),
        backgroundColor: Colors.green,
      ),
    );
    
    print('=== TEST HIVE SERIALIZATION COMPLETE ===');
  }

  void _clearAndReinitialize(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Nuclear Reset'),
          content: const Text('This action will clear ALL data and reinitialize Hive. This will fix any serialization issues but will delete all your data. This cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Nuclear Reset'),
              onPressed: () async {
                Navigator.of(context).pop();
                
                print('=== NUCLEAR RESET START ===');
                
                try {
                  // Clear all providers
                  await Provider.of<StockProvider>(context, listen: false).clearAllStock();
                  await Provider.of<OrderProvider>(context, listen: false).clearAllOrders();
                  
                  // Nuclear reset Hive
                  await HiveService.nuclearReset();
                  
                  // Reinitialize providers
                  await Provider.of<MenuProvider>(context, listen: false).initialize();
                  await Provider.of<OrderProvider>(context, listen: false).initialize();
                  await Provider.of<RecipeProvider>(context, listen: false).initialize();
                  
                  print('✅ Nuclear reset completed');
                  print('=== NUCLEAR RESET COMPLETE ===');
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nuclear reset completed. All data cleared and Hive reinitialized.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  print('❌ Nuclear reset failed: $e');
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Nuclear reset failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _clearOrdersOnly(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear Orders Only'),
          content: const Text('Are you sure you want to clear only the orders? This will delete all order data but keep stock and recipes.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Clear'),
              onPressed: () {
                Provider.of<OrderProvider>(context, listen: false).clearAllOrders();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _simpleHiveTest(BuildContext context) {
    print('=== SIMPLE HIVE TEST ===');
    
    // Use the OrderProvider's simple test method
    Provider.of<OrderProvider>(context, listen: false).simpleHiveTest();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Simple Hive test started. Check console for results.'),
        backgroundColor: Colors.blue,
      ),
    );
    
    print('=== SIMPLE HIVE TEST COMPLETE ===');
  }

  void _testRealStockReduction(BuildContext context) {
    print('=== TEST REAL STOCK REDUCTION ===');
    
    // Use the OrderProvider's test method
    Provider.of<OrderProvider>(context, listen: false).testStockReductionWithRealItem();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Real stock reduction test started. Check console for results.'),
        backgroundColor: Colors.blue,
      ),
    );
    
    print('=== TEST REAL STOCK REDUCTION COMPLETE ===');
  }

  void _testCompleteWorkflow(BuildContext context) {
    print('=== TEST COMPLETE WORKFLOW ===');
    
    // Use the OrderProvider's test method
    Provider.of<OrderProvider>(context, listen: false).testCompleteWorkflow();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Complete workflow test started. Check console for results.'),
        backgroundColor: Colors.blue,
      ),
    );
    
    print('=== TEST COMPLETE WORKFLOW COMPLETE ===');
  }

  void _testDirectStockReduction(BuildContext context) {
    print('=== TEST DIRECT STOCK REDUCTION ===');
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    final stockItems = menuProvider.getStockItems();

    if (stockItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No stock items to reduce'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final firstItem = stockItems.first;
    final newQuantity = (firstItem.quantity - 1).clamp(0.0, double.infinity);

    print('Reducing ${firstItem.name} from ${firstItem.quantity} to $newQuantity');

    menuProvider.updateStockQuantity(firstItem.id, newQuantity);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reduced ${firstItem.name} by 1 unit'),
        backgroundColor: Colors.green,
      ),
    );

    print('=== TEST DIRECT STOCK REDUCTION COMPLETE ===');
  }

  void _testOrderCreationWithVerification(BuildContext context) {
    print('=== TEST ORDER CREATION WITH VERIFICATION ===');
    
    // Use the OrderProvider's test method
    Provider.of<OrderProvider>(context, listen: false).testOrderCreationWithVerification();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Test order creation with verification started. Check console for results.'),
        backgroundColor: Colors.blue,
      ),
    );
    
    print('=== TEST ORDER CREATION WITH VERIFICATION COMPLETE ===');
  }
}
