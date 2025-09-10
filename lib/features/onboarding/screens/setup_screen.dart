import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../shared/providers/app_provider.dart';
import '../../home/screens/home_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cafeNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  String _selectedCurrency = '₹';
  File? _cafePhoto;
  final ImagePicker _picker = ImagePicker();

  final List<String> _currencies = ['₹', '\$', '€', '£', '¥'];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _cafePhoto = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Error picking image';
        if (e.toString().contains('permission')) {
          errorMessage = 'Permission denied. Please grant camera/storage permissions in app settings.';
        } else if (e.toString().contains('camera')) {
          errorMessage = 'Camera not available. Please check camera permissions.';
        } else if (e.toString().contains('gallery')) {
          errorMessage = 'Gallery access denied. Please check storage permissions.';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Settings',
              textColor: Colors.white,
              onPressed: () {
                // Show a dialog explaining how to enable permissions
                _showPermissionHelpDialog();
              },
            ),
          ),
        );
      }
      print('Image picker error: $e');
    }
  }

  void _showPermissionHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Help'),
        content: const Text(
          'To use camera and gallery features:\n\n'
          '1. Go to your device Settings\n'
          '2. Find "Apps" or "Application Manager"\n'
          '3. Find "Cafe Manager Lite"\n'
          '4. Tap "Permissions"\n'
          '5. Enable Camera and Storage permissions\n\n'
          'Then try taking a photo again!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: const Text('Choose where to pick the cafe photo from'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
            child: const Text('Camera'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
            child: const Text('Gallery'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cafeNameController.dispose();
    _ownerNameController.dispose();
    super.dispose();
  }

  void _completeSetup() async {
    if (_formKey.currentState!.validate()) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      
      print('SetupScreen: Starting setup completion');
      print('SetupScreen: Cafe Name = ${_cafeNameController.text.trim()}');
      print('SetupScreen: Owner Name = ${_ownerNameController.text.trim()}');
      print('SetupScreen: Currency = $_selectedCurrency');
      print('SetupScreen: Has Photo = ${_cafePhoto != null}');
      
      appProvider.updateCafeName(_cafeNameController.text.trim());
      appProvider.updateUserName(_ownerNameController.text.trim());
      appProvider.updateCurrency(_selectedCurrency);
      
      // Save cafe photo if selected
      if (_cafePhoto != null) {
        appProvider.updateCafePhoto(_cafePhoto!.path);
      }
      
      appProvider.setFirstTimeComplete();
      
      // Wait a bit to ensure settings are saved
      await Future.delayed(const Duration(milliseconds: 500));
      
      print('SetupScreen: Setup completed, navigating to HomeScreen');
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const HomeScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardVisible = keyboardHeight > 0;
    final availableHeight = screenHeight - keyboardHeight;
    
    return ResponsiveScaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          'Setup Your Cafe',
          style: ResponsiveTextStyles.getTitleStyle(context),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.buttonText,
        automaticallyImplyLeading: false,
      ),
      body: ResponsiveSafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculate responsive spacing based on screen size and keyboard visibility
            final isSmallScreen = ResponsiveUtils.isSmallScreen(context);
            final spacing = ResponsiveUtils.getKeyboardAwareSpacing(context);
            
            return SingleChildScrollView(
              padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
              child: Container(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 
                              MediaQuery.of(context).padding.top - 
                              MediaQuery.of(context).padding.bottom,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Welcome section
                      Container(
                        padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(
                            ResponsiveUtils.getResponsiveBorderRadius(context),
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.coffee,
                              size: ResponsiveUtils.getResponsiveIconSize(context),
                              color: AppColors.buttonText,
                            ),
                            SizedBox(height: spacing),
                            Text(
                              'Let\'s set up your cafe',
                              style: ResponsiveTextStyles.getHeadlineStyle(context).copyWith(
                                color: AppColors.buttonText,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: spacing / 2),
                            Text(
                              'Tell us a bit about your cafe to personalize your experience',
                              style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
                                color: AppColors.buttonText.withOpacity(0.8),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      
                      SizedBox(height: spacing * 2),
                      
                      // Form fields section
                      Column(
                        children: [
                          // Cafe name field
                          TextFormField(
                            controller: _cafeNameController,
                            decoration: InputDecoration(
                              labelText: 'Cafe Name',
                              hintText: 'Enter your cafe name',
                              prefixIcon: const Icon(Icons.store),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  ResponsiveUtils.getResponsiveBorderRadius(context),
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your cafe name';
                              }
                              return null;
                            },
                          ),
                          
                          SizedBox(height: spacing * 1.5),
                          
                          // Owner name field
                          TextFormField(
                            controller: _ownerNameController,
                            decoration: InputDecoration(
                              labelText: 'Owner Name',
                              hintText: 'Enter your name',
                              prefixIcon: const Icon(Icons.person),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  ResponsiveUtils.getResponsiveBorderRadius(context),
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter your name';
                              }
                              return null;
                            },
                          ),
                          
                          SizedBox(height: spacing * 1.5),
                          
                          // Currency selection
                          DropdownButtonFormField<String>(
                            value: _selectedCurrency,
                            decoration: InputDecoration(
                              labelText: 'Currency',
                              prefixIcon: const Icon(Icons.attach_money),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  ResponsiveUtils.getResponsiveBorderRadius(context),
                                ),
                              ),
                            ),
                            items: _currencies.map((currency) {
                              return DropdownMenuItem(
                                value: currency,
                                child: Text(currency),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCurrency = value!;
                              });
                            },
                          ),
                          
                          SizedBox(height: spacing * 1.5),
                          
                          // Cafe Photo Section
                          Container(
                            padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                ResponsiveUtils.getResponsiveBorderRadius(context),
                              ),
                              border: Border.all(
                                color: AppColors.secondary.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cafe Photo',
                                  style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: spacing * 0.5),
                                Text(
                                  'Add a photo of your cafe to personalize the app',
                                  style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
                                    color: AppColors.textPrimary.withOpacity(0.7),
                                  ),
                                ),
                                SizedBox(height: spacing),
                                
                                // Photo Display or Placeholder
                                Center(
                                  child: GestureDetector(
                                    onTap: _showImageSourceDialog,
                                    child: Container(
                                      width: 120,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(
                                          ResponsiveUtils.getResponsiveBorderRadius(context),
                                        ),
                                        border: Border.all(
                                          color: AppColors.secondary.withOpacity(0.5),
                                          width: 2,
                                          style: BorderStyle.solid,
                                        ),
                                      ),
                                      child: _cafePhoto != null
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(
                                                ResponsiveUtils.getResponsiveBorderRadius(context),
                                              ),
                                              child: Image.file(
                                                _cafePhoto!,
                                                width: 120,
                                                height: 120,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          : Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.add_a_photo,
                                                  size: 40,
                                                  color: AppColors.secondary,
                                                ),
                                                SizedBox(height: spacing * 0.25),
                                                Text(
                                                  'Add Photo',
                                                  style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
                                                    color: AppColors.secondary,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                                
                                SizedBox(height: spacing * 0.5),
                                
                                // Photo Action Buttons
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _pickImage(ImageSource.camera),
                                        icon: const Icon(Icons.camera_alt),
                                        label: const Text('Camera'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AppColors.primary,
                                          side: BorderSide(color: AppColors.primary),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: spacing * 0.5),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => _pickImage(ImageSource.gallery),
                                        icon: const Icon(Icons.photo_library),
                                        label: const Text('Gallery'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AppColors.primary,
                                          side: BorderSide(color: AppColors.primary),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                
                                if (_cafePhoto != null) ...[
                                  SizedBox(height: spacing * 0.5),
                                  Center(
                                    child: TextButton.icon(
                                      onPressed: () {
                                        setState(() {
                                          _cafePhoto = null;
                                        });
                                      },
                                      icon: const Icon(Icons.delete_outline),
                                      label: const Text('Remove Photo'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                      
                      // Dynamic spacer based on screen size
                      SizedBox(height: isSmallScreen ? spacing : spacing * 3),
                      
                      // Complete setup button
                      ResponsiveWidgets.responsiveButton(
                        context: context,
                        onPressed: _completeSetup,
                        backgroundColor: AppColors.action,
                        foregroundColor: AppColors.textPrimary,
                        child: Text(
                          'Complete Setup',
                          style: ResponsiveTextStyles.getButtonStyle(context).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      
                      // Add bottom padding for better spacing
                      SizedBox(height: spacing),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
