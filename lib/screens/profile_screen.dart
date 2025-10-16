import 'package:flutter/material.dart';
import 'dart:io';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../services/storage_service.dart';
import '../models/user.dart';
import '../models/user_auth.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? _user;
  UserAuth? _userAuth;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserData();
  }

  void _loadUserData() {
    setState(() {
      _user = StorageService.getCurrentUser();
      _userAuth = StorageService.getCurrentUserAuth();
      
      // Debug: Print user data to see what we're getting
      print('DEBUG: Profile Screen - User: ${_user?.toString()}');
      print('DEBUG: Profile Screen - UserAuth: ${_userAuth?.toString()}');
      if (_userAuth != null) {
        print('DEBUG: Profile Screen - Full Name: ${_userAuth!.fullName}');
        print('DEBUG: Profile Screen - Email: ${_userAuth!.email}');
        print('DEBUG: Profile Screen - Initials: ${_userAuth!.initials}');
      }
    });
  }

  String _getUserLevelText() {
    final exercisesCompleted = _user?.totalExercisesCompleted ?? 0;
    if (exercisesCompleted == 0) return 'Beginner';
    if (exercisesCompleted < 10) return 'Beginner';
    if (exercisesCompleted < 25) return 'Intermediate';
    if (exercisesCompleted < 50) return 'Advanced';
    if (exercisesCompleted < 100) return 'Expert';
    return 'Master';
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.infoBlue, AppColors.primaryPurple],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.help_outline_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Help & Support',
              style: AppTypography.title3.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHelpItem(
                icon: Icons.question_answer_outlined,
                title: 'FAQ',
                description: 'Visit our FAQ section for common questions',
              ),
              const SizedBox(height: AppSpacing.spacing3),
              _buildHelpItem(
                icon: Icons.bug_report_outlined,
                title: 'Report a Bug',
                description: 'Help us improve by reporting issues',
              ),
              const SizedBox(height: AppSpacing.spacing3),
              _buildHelpItem(
                icon: Icons.star_outline,
                title: 'Rate Us',
                description: 'Enjoying the app? Leave us a review!',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: AppTypography.body.copyWith(
                color: AppColors.primaryPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primaryPurple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.primaryPurple,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.callout.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.successGreen, Colors.green.shade400],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.info_outline_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'About',
              style: AppTypography.title3.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAboutItem(
                icon: Icons.apps_rounded,
                title: 'App Name',
                description: 'Short Notes Trainer',
              ),
              const SizedBox(height: AppSpacing.spacing3),
              _buildAboutItem(
                icon: Icons.verified_rounded,
                title: 'Version',
                description: '1.0.0',
              ),
              const SizedBox(height: AppSpacing.spacing3),
              _buildAboutItem(
                icon: Icons.description_outlined,
                title: 'Description',
                description: 'Master speed note-taking through abbreviation techniques',
              ),
              const SizedBox(height: AppSpacing.spacing3),
              _buildAboutItem(
                icon: Icons.copyright_rounded,
                title: 'Copyright',
                description: '© 2025 Short Notes Trainer',
              ),
              const SizedBox(height: AppSpacing.spacing3),
              _buildAboutItem(
                icon: Icons.policy_outlined,
                title: 'License',
                description: 'All rights reserved',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: AppTypography.body.copyWith(
                color: AppColors.successGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.successGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.successGreen,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.callout.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleLogout() async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.errorRed,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      // Perform logout
      await StorageService.logout();
      
      // Navigate to login screen
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/login',
          (route) => false,
        );
      }
    }
  }

  Future<void> _handleDeleteAccount() async {
    // Show warning dialog with detailed information
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_rounded,
              color: AppColors.errorRed,
              size: 28,
            ),
            const SizedBox(width: 12),
            const Text('Delete Account?'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '⚠️ This action cannot be undone!',
                style: AppTypography.callout.copyWith(
                  color: AppColors.errorRed,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.spacing4),
              Text(
                'The following data will be permanently deleted:',
                style: AppTypography.body.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.spacing3),
              _buildDeletionItem('Your account credentials (email & password)'),
              _buildDeletionItem('All your progress data (WPM, scores, streaks)'),
              _buildDeletionItem('All your notes and live practice sessions'),
              _buildDeletionItem('All your custom abbreviations'),
              _buildDeletionItem('Your exercise completion history'),
              const SizedBox(height: AppSpacing.spacing4),
              Container(
                padding: const EdgeInsets.all(AppSpacing.spacing3),
                decoration: BoxDecoration(
                  color: AppColors.warningAmber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  border: Border.all(
                    color: AppColors.warningAmber.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.warningAmber,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'System exercises and content will be kept for other users',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      // Show loading indicator
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      // Perform account deletion
      await _performAccountDeletion();
      
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }
      
      // Navigate to welcome screen
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/welcome',
          (route) => false,
        );
      }
    }
  }

  Widget _buildDeletionItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacing2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.close,
            color: AppColors.errorRed,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _performAccountDeletion() async {
    try {
      // Get current user ID before deletion
      final userId = _userAuth?.id;
      
      // Delete user authentication data
      if (userId != null) {
        await StorageService.deleteUserAuth(userId);
      }
      
      // Delete user profile data
      await StorageService.deleteUser();
      
      // Delete all user notes
      await StorageService.clearAllNotes();
      
      // Delete all user progress
      await StorageService.clearAllUserProgress();
      
      // Delete all user's custom abbreviations
      await StorageService.clearUserAbbreviations();
      
      // Delete all live sessions
      await StorageService.clearAllLiveSessions();
      
      print('DEBUG: Account deleted successfully');
    } catch (e) {
      print('ERROR: Failed to delete account: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting account: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('DEBUG: ProfileScreen build() called');
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      body: RefreshIndicator(
        onRefresh: () async {
          _loadUserData();
        },
        child: CustomScrollView(
          slivers: [
            // Custom App Bar with Profile Header
            _buildSliverAppBar(),
            
            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.spacing4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.spacing4),
                    
                    // User Stats
                    _buildUserStats(),
                    
                    const SizedBox(height: AppSpacing.spacing6),
                    
                    // Settings Section
                    _buildSettingsSection(),
                    
                    const SizedBox(height: AppSpacing.spacing4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 280,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.backgroundPrimary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryPurple.withOpacity(0.3),
                AppColors.backgroundPrimary.withOpacity(0.5),
                AppColors.backgroundPrimary,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: AppSpacing.spacing8),
                
                // Profile Picture
                Stack(
                  children: [
                    GestureDetector(
                      onTap: _user?.isGuest != true ? () async {
                        // Navigate to edit profile
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                        
                        // Reload user data if changes were saved
                        if (result == true) {
                          _loadUserData();
                        }
                      } : null,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.primaryPurple, AppColors.infoBlue],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryPurple.withOpacity(0.5),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                              spreadRadius: 2,
                            ),
                          ],
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 4,
                          ),
                        ),
                        child: _userAuth != null && _userAuth!.profilePicturePath != null
                            ? ClipOval(
                                child: Image.file(
                                  File(_userAuth!.profilePicturePath!),
                                  fit: BoxFit.cover,
                                  width: 120,
                                  height: 120,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildInitialsAvatar(120);
                                  },
                                ),
                              )
                            : _buildInitialsAvatar(120),
                      ),
                    ),
                    
                    // Edit Button (only for non-guest users)
                    if (_user?.isGuest != true)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () async {
                            // Navigate to edit profile
                            final result = await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const EditProfileScreen(),
                              ),
                            );
                            
                            // Reload user data if changes were saved
                            if (result == true) {
                              _loadUserData();
                            }
                          },
                          child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppColors.primaryPurple, AppColors.infoBlue],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.backgroundPrimary,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryPurple.withOpacity(0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          ),
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: AppSpacing.spacing4),
                
                // User Name
                Text(
                  _user?.isGuest == true 
                      ? 'Guest User' 
                      : (_userAuth?.fullName ?? 'User'),
                  style: AppTypography.title2.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.3),
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: AppSpacing.spacing1),
                
                // Email
                Text(
                  _user?.isGuest == true 
                      ? 'Using without account' 
                      : (_userAuth?.email ?? 'email@example.com'),
                  style: AppTypography.body.copyWith(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.2),
                        offset: const Offset(0, 1),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: AppSpacing.spacing3),
                
                // Level Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.spacing4,
                    vertical: AppSpacing.spacing2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _getUserLevelText(),
                        style: AppTypography.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar(double size) {
    // Show guest icon for guest users
    if (_user?.isGuest == true) {
      return Center(
        child: Icon(
          Icons.person_outline,
          color: Colors.white,
          size: size * 0.5,
        ),
      );
    }
    
    return Center(
      child: Text(
        _userAuth?.initials ?? 'U',
        style: AppTypography.largeTitle.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.4,
        ),
      ),
    );
  }

  Widget _buildUserStats() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spacing6),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(
          color: AppColors.backgroundTertiary,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Progress',
            style: AppTypography.headline.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          
          const SizedBox(height: AppSpacing.spacing4),
          
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  title: 'Current WPM',
                  value: '${(_user?.currentWPM ?? 0).toStringAsFixed(1)}',
                  icon: Icons.speed,
                  color: AppColors.primaryPurple,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              Expanded(
                child: _buildStatItem(
                  title: 'Baseline WPM',
                  value: '${(_user?.baselineWPM ?? 0).toStringAsFixed(1)}',
                  icon: Icons.trending_up,
                  color: AppColors.successGreen,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSpacing.spacing4),
          
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  title: 'Streak',
                  value: '${_user?.streakDays ?? 0} days',
                  icon: Icons.local_fire_department,
                  color: AppColors.warningAmber,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing4),
              Expanded(
                child: _buildStatItem(
                  title: 'Level',
                  value: _getUserLevelText(),
                  icon: Icons.star,
                  color: AppColors.infoBlue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.spacing4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: AppSpacing.spacing2),
          Text(
            value,
            style: AppTypography.title3.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing1),
          Text(
            title,
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Upgrade to Account Card (for guest users only)
        if (_user?.isGuest == true) ...[
          _buildUpgradeCard(),
          const SizedBox(height: AppSpacing.spacing4),
        ],
        
        // Help & Support Card
        _buildSettingsCard(
          icon: Icons.help_outline_rounded,
          title: 'Help & Support',
          subtitle: 'Get help and contact support',
          gradient: const LinearGradient(
            colors: [AppColors.infoBlue, AppColors.primaryPurple],
          ),
          onTap: _showHelpDialog,
        ),
        
        const SizedBox(height: AppSpacing.spacing4),
        
        // About Card
        _buildSettingsCard(
          icon: Icons.info_outline_rounded,
          title: 'About',
          subtitle: 'App version and information',
          gradient: LinearGradient(
            colors: [AppColors.successGreen, Colors.green.shade400],
          ),
          onTap: _showAboutDialog,
        ),
        
        const SizedBox(height: AppSpacing.spacing4),
        
        // Logout Card
        _buildSettingsCard(
          icon: Icons.logout_rounded,
          title: 'Logout',
          subtitle: 'Sign out of your account',
          gradient: LinearGradient(
            colors: [AppColors.errorRed, Colors.red.shade400],
          ),
          onTap: _handleLogout,
          isDestructive: true,
        ),
        
        const SizedBox(height: AppSpacing.spacing4),
        
        // Delete Account Card
        _buildSettingsCard(
          icon: Icons.delete_forever_rounded,
          title: 'Delete Account',
          subtitle: 'Permanently delete your account and all data',
          gradient: LinearGradient(
            colors: [Colors.red.shade900, AppColors.errorRed],
          ),
          onTap: _handleDeleteAccount,
          isDestructive: true,
        ),
      ],
    );
  }

  Widget _buildUpgradeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spacing5),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF667eea), // Blue-purple
            Color(0xFF764ba2), // Purple
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_circle_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.spacing3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'You\'re using as Guest',
                      style: AppTypography.title3.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Create an account to secure your progress',
                      style: AppTypography.caption.copyWith(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSpacing.spacing4),
          
          // Benefits list
          _buildBenefitItem('Secure your progress with an account'),
          _buildBenefitItem('Sync across devices (future feature)'),
          _buildBenefitItem('Never lose your notes and achievements'),
          
          const SizedBox(height: AppSpacing.spacing4),
          
          // Upgrade Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _handleUpgradeToAccount,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF667eea),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.rocket_launch_rounded, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Create Account',
                    style: AppTypography.buttonPrimary.copyWith(
                      color: const Color(0xFF667eea),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Colors.white,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.caption.copyWith(
                color: Colors.white.withOpacity(0.95),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleUpgradeToAccount() {
    // Navigate to signup screen
    Navigator.of(context).pushNamed('/signup');
  }

  Widget _buildSettingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Gradient gradient,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(
          color: AppColors.backgroundTertiary.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.backgroundPrimary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.spacing4),
            child: Row(
              children: [
                // Icon with Gradient Background
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: gradient.colors.first.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                
                const SizedBox(width: AppSpacing.spacing4),
                
                // Title and Subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.callout.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.spacing1),
                      Text(
                        subtitle,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Arrow Icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundTertiary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}
