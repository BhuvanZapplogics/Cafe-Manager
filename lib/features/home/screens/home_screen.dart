import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../shared/providers/app_provider.dart';
import '../../../shared/providers/menu_provider.dart';
import '../../../shared/providers/order_provider.dart';
import '../../../shared/providers/stock_provider.dart';
import '../../../shared/providers/recipe_provider.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/daily_summary_card.dart';
import '../widgets/low_stock_alert_card.dart';
import '../../menu/screens/menu_screen.dart';
import '../../orders/screens/orders_screen.dart';
import '../../stock/screens/stock_screen.dart';
import '../../reports/screens/reports_screen.dart';
import '../../../core/database/hive_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().initialize();
      context.read<MenuProvider>().initialize();
      context.read<OrderProvider>().initialize();
      // StockProvider is already initialized in main.dart
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0 ? AppBar(
        title: Consumer<AppProvider>(
          builder: (context, appProvider, child) {
            final cafeName = appProvider.cafeName.trim();
            return Text(
              cafeName.isNotEmpty && cafeName != 'ty' 
                ? cafeName 
                : AppStrings.home,  // Show "Home" instead of empty or "ty"
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                fontFamily: 'Dancing Script',
                letterSpacing: 0.8,
                color: Colors.white,
                shadows: [
                  Shadow(
                    offset: const Offset(2, 2),
                    blurRadius: 4,
                    color: Colors.black.withOpacity(0.4),
                  ),
                  Shadow(
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                    color: Colors.amber.withOpacity(0.3),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [],
      ) : null,
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textPrimary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: AppStrings.home,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: AppStrings.menu,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: AppStrings.orders,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: AppStrings.stock,
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: AppStrings.reports,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return _buildMenuContent();
      case 2:
        return _buildOrdersContent();
      case 3:
        return _buildStockContent();
      case 4:
        return _buildReportsContent();
      default:
        return _buildHomeContent();
    }
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        children: [
          // Cafe Photo Banner Section
          Consumer<AppProvider>(
            builder: (context, appProvider, child) {
              if (appProvider.cafePhotoPath.isNotEmpty) {
                return Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.4, // 40% of screen height
                  margin: EdgeInsets.only(bottom: ResponsiveUtils.getResponsiveSpacing(context)),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      ResponsiveUtils.getResponsiveBorderRadius(context),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Cafe Photo Background
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.getResponsiveBorderRadius(context),
                        ),
                        child: Image.file(
                          File(appProvider.cafePhotoPath),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: double.infinity,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary,
                                    AppColors.secondary,
                                  ],
                                ),
                              ),
                              child: Icon(
                                Icons.store,
                                size: 80,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                      ),
                      
                      // Light overlay for better text readability while keeping image bright
                      Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            ResponsiveUtils.getResponsiveBorderRadius(context),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.2),
                              Colors.black.withOpacity(0.1),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      
                      // Welcome Text Overlay
                      Positioned(
                        bottom: ResponsiveUtils.getResponsiveSpacing(context),
                        left: ResponsiveUtils.getResponsiveSpacing(context),
                        right: ResponsiveUtils.getResponsiveSpacing(context),
                        child: ResponsiveWidgets.responsiveColumn(
                          context: context,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome back, ${appProvider.userName.isNotEmpty ? appProvider.userName : 'User'}!',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Dancing Script',
                                letterSpacing: 1.0,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(2, 2),
                                    blurRadius: 4,
                                    color: Colors.black.withOpacity(0.8),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                            Text(
                              'Ready to manage your café operations?',
                              style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(1, 1),
                                    blurRadius: 2,
                                    color: Colors.black.withOpacity(0.6),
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
              } else {
                // Fallback when no photo is available
                return ResponsiveWidgets.responsiveCard(
                  context: context,
                  child: ResponsiveWidgets.responsiveColumn(
                    context: context,
                    children: [
                      Icon(
                        Icons.store,
                        size: ResponsiveUtils.getResponsiveIconSize(context) * 2,
                        color: AppColors.primary,
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                      Text(
                        'Welcome back, ${appProvider.userName.isNotEmpty ? appProvider.userName : 'User'}!',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Dancing Script',
                          letterSpacing: 0.8,
                          color: AppColors.primary,
                          shadows: [
                            Shadow(
                              offset: const Offset(1, 1),
                              blurRadius: 2,
                              color: Colors.black.withOpacity(0.2),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                      Text(
                        'Ready to manage your café operations?',
                        style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
          
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          
          // Low Stock Alert (if any)
          const LowStockAlertCard(),
          
          // Daily Summary
          const DailySummaryCard(),
          
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
          
          // Quick Actions
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              fontFamily: 'Dancing Script',
              letterSpacing: 0.6,
              color: AppColors.primary,
              shadows: [
                Shadow(
                  offset: const Offset(1, 1),
                  blurRadius: 2,
                  color: Colors.black.withOpacity(0.2),
                ),
              ],
            ),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: ResponsiveUtils.getGridColumns(context),
            childAspectRatio: ResponsiveUtils.isMobile(context) ? 1.0 : 1.2,  // Reduced slightly for taller cards
            crossAxisSpacing: ResponsiveUtils.getResponsiveSpacing(context) * 0.5,
            mainAxisSpacing: ResponsiveUtils.getResponsiveSpacing(context) * 0.5,
            children: [
              QuickActionCard(
                title: AppStrings.createMenu,
                icon: Icons.restaurant_menu,
                color: AppColors.primary,
                onTap: () {
                  setState(() {
                    _currentIndex = 1;
                  });
                },
              ),
              QuickActionCard(
                title: AppStrings.recordOrder,
                icon: Icons.add_shopping_cart,
                color: AppColors.action,
                onTap: () {
                  setState(() {
                    _currentIndex = 2;
                  });
                },
              ),
              QuickActionCard(
                title: AppStrings.viewEarnings,
                icon: Icons.analytics,
                color: AppColors.success,
                onTap: () {
                  setState(() {
                    _currentIndex = 4;
                  });
                },
              ),
              QuickActionCard(
                title: AppStrings.checkStock,
                icon: Icons.inventory,
                color: AppColors.warning,
                onTap: () {
                  setState(() {
                    _currentIndex = 3;
                  });
                },
              ),
            ],
          ),
          
          // Add bottom padding to prevent overflow
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
        ],
      ),
    );
  }

  Widget _buildMenuContent() {
    return const MenuScreen();
  }

  Widget _buildOrdersContent() {
    return const OrdersScreen();
  }

  Widget _buildStockContent() {
    return const StockScreen();
  }

  Widget _buildReportsContent() {
    return const ReportsScreen();
  }



  void _clearAllData() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuclear Reset'),
        content: const Text('This will completely delete ALL data and restart the database. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              try {
                // Nuclear reset - completely delete all data
                await HiveService.nuclearReset();
                
                // Reinitialize providers
                context.read<MenuProvider>().initialize();
                context.read<OrderProvider>().initialize();
                context.read<StockProvider>().initialize();
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Nuclear reset completed! Database is now clean.'),
                      backgroundColor: AppColors.success,
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('❌ Nuclear reset failed: $e'),
                      backgroundColor: AppColors.error,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Nuclear Reset'),
          ),
        ],
      ),
    );
  }


}
