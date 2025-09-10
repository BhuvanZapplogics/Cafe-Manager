class AppStrings {
  // App Information
  static const String appName = 'CaféManager Lite';
  static const String appDescription = 'Smart Daily Café Operations App';
  
  // Navigation
  static const String home = 'Home';
  static const String menu = 'Menu';
  static const String orders = 'Orders';
  static const String stock = 'Stock';
  static const String reports = 'Reports';
  static const String settings = 'Settings';
  
  // Menu Management
  static const String addMenuItem = 'Add Menu Item';
  static const String editMenuItem = 'Edit Menu Item';
  static const String menuItemName = 'Item Name';
  static const String menuItemDescription = 'Description';
  static const String menuItemPrice = 'Price';
  static const String menuItemCategory = 'Category';
  static const String menuItemAvailable = 'Available';
  
  // Categories
  static const String drinks = 'Drinks';
  static const String snacks = 'Snacks';
  static const String mains = 'Mains';
  static const String desserts = 'Desserts';
  static const String other = 'Other';
  
  // Orders
  static const String newOrder = 'New Order';
  static const String orderDetails = 'Order Details';
  static const String orderHistory = 'Order History';
  static const String customerNotes = 'Customer Notes';
  static const String totalAmount = 'Total Amount';
  static const String orderStatus = 'Order Status';
  
  // Order Status
  static const String pending = 'Pending';
  static const String paid = 'Paid';
  static const String cancelled = 'Cancelled';
  
  // Stock Management
  static const String addIngredient = 'Add Ingredient';
  static const String editIngredient = 'Edit Ingredient';
  static const String ingredientName = 'Ingredient Name';
  static const String currentStock = 'Current Stock';
  static const String unit = 'Unit';
  static const String alertThreshold = 'Alert Threshold';
  static const String ingredientCategory = 'Category';
  
  // Stock Categories
  static const String perishable = 'Perishable';
  static const String nonPerishable = 'Non-Perishable';
  
  // Units
  static const String kg = 'kg';
  static const String liters = 'liters';
  static const String pieces = 'pieces';
  static const String grams = 'grams';
  
  // Reports
  static const String dailyEarnings = 'Daily Earnings';
  static const String earningsReport = 'Earnings Report';
  static const String exportReport = 'Export Report';
  static const String totalSales = 'Total Sales';
  static const String paidOrders = 'Paid Orders';
  static const String pendingOrders = 'Pending Orders';
  
  // Staff Notes
  static const String staffNotes = 'Staff Notes';
  static const String addNote = 'Add Note';
  static const String noteContent = 'Note Content';
  static const String author = 'Author';
  
  // Settings
  static const String appSettings = 'App Settings';
  static const String cafeName = 'Café Name';
  static const String userName = 'User Name';
  static const String currency = 'Currency';
  static const String theme = 'Theme';
  static const String language = 'Language';
  static const String premium = 'Premium';
  static const String about = 'About';
  
  // Actions
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String add = 'Add';
  static const String confirm = 'Confirm';
  static const String export = 'Export';
  static const String share = 'Share';
  
  // Messages
  static const String itemAdded = 'Item added successfully';
  static const String itemUpdated = 'Item updated successfully';
  static const String itemDeleted = 'Item deleted successfully';
  static const String orderCreated = 'Order created successfully';
  static const String orderUpdated = 'Order updated successfully';
  static const String lowStockAlert = 'Low stock alert';
  static const String reportExported = 'Report exported successfully';
  
  // Errors
  static const String errorOccurred = 'An error occurred';
  static const String fieldRequired = 'This field is required';
  static const String invalidPrice = 'Please enter a valid price';
  static const String invalidQuantity = 'Please enter a valid quantity';
  
  // Onboarding
  static const String welcomeTitle = 'Welcome to CaféManager Lite';
  static const String welcomeSubtitle = 'Manage your café operations with ease';
  static const String getStarted = 'Get Started';
  static const String skip = 'Skip';
  
  // Quick Actions
  static const String createMenu = 'Create Menu';
  static const String recordOrder = 'Record Order';
  static const String viewEarnings = 'View Earnings';
  static const String checkStock = 'Check Stock';
}

/// Currency formatting utility
class CurrencyFormatter {
  static String format(double amount, String currency) {
    return '$currency${amount.toStringAsFixed(2)}';
  }
  
  static String formatWithSymbol(double amount, String currency) {
    return '$currency${amount.toStringAsFixed(2)}';
  }
}
