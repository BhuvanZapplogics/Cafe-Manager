import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/database/hive_service.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/constants/responsive_constants.dart';
import 'shared/providers/app_provider.dart';
import 'shared/providers/menu_provider.dart';
import 'shared/providers/order_provider.dart';
import 'shared/providers/stock_provider.dart';
import 'shared/providers/recipe_provider.dart';
import 'features/splash/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await HiveService.initialize();
  
  // Remove this line as it clears onboarding progress
  // await HiveService.clearAllData();
  
  runApp(const CafeManagerApp());
}

class CafeManagerApp extends StatelessWidget {
  const CafeManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => StockProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => RecipeProvider()..initialize()),
      ],
      child: Builder(
        builder: (context) {
          // Connect providers for syncing
          final menuProvider = context.read<MenuProvider>();
          final stockProvider = context.read<StockProvider>();
          final recipeProvider = context.read<RecipeProvider>();
          final orderProvider = context.read<OrderProvider>();
          
          print('=== PROVIDER CONNECTIONS ===');
          print('MenuProvider hash: ${menuProvider.hashCode}');
          print('StockProvider hash: ${stockProvider.hashCode}');
          print('RecipeProvider hash: ${recipeProvider.hashCode}');
          print('OrderProvider hash: ${orderProvider.hashCode}');
          
          menuProvider.setStockProvider(stockProvider);
          menuProvider.setRecipeProvider(recipeProvider);
          orderProvider.setProviders(recipeProvider, menuProvider);
          
          print('✅ Provider connections established');
          print('=== PROVIDER CONNECTIONS COMPLETE ===');
          
          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.primary,
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: AppColors.background,
              appBarTheme: const AppBarTheme(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.buttonText,
                elevation: 0,
                centerTitle: true,
              ),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.action,
                  foregroundColor: AppColors.buttonText,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              cardTheme: CardThemeData(
                color: AppColors.surface,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.secondary),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
              // Responsive text themes
              textTheme: TextTheme(
                displayLarge: TextStyle(
                  fontSize: ResponsiveConstants.fontSizeDisplay,
                  fontWeight: FontWeight.bold,
                ),
                headlineLarge: TextStyle(
                  fontSize: ResponsiveConstants.fontSizeHeadline,
                  fontWeight: FontWeight.bold,
                ),
                titleLarge: TextStyle(
                  fontSize: ResponsiveConstants.fontSizeXXL,
                  fontWeight: FontWeight.w600,
                ),
                titleMedium: TextStyle(
                  fontSize: ResponsiveConstants.fontSizeXL,
                  fontWeight: FontWeight.w500,
                ),
                bodyLarge: TextStyle(
                  fontSize: ResponsiveConstants.fontSizeL,
                ),
                bodyMedium: TextStyle(
                  fontSize: ResponsiveConstants.fontSizeM,
                ),
                labelLarge: TextStyle(
                  fontSize: ResponsiveConstants.fontSizeM,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
