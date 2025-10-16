import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';
import '../services/storage_service.dart';
import '../models/abbreviation.dart';
import 'abbreviation_detail_screen.dart';

class AbbreviationsLearningScreen extends StatefulWidget {
  const AbbreviationsLearningScreen({super.key});

  @override
  State<AbbreviationsLearningScreen> createState() => _AbbreviationsLearningScreenState();
}

class _AbbreviationsLearningScreenState extends State<AbbreviationsLearningScreen> {
  int _selectedCategoryIndex = 0;

  final List<String> _categories = ['All', 'Business', 'Academic', 'General'];

  // Simple hardcoded abbreviations list (as fallback)
  final List<Map<String, String>> _hardcodedAbbreviations = [
    {'full': 'meeting', 'short': 'mtg', 'category': 'Business'},
    {'full': 'project', 'short': 'proj', 'category': 'Business'},
    {'full': 'budget', 'short': 'budg', 'category': 'Business'},
    {'full': 'manager', 'short': 'mgr', 'category': 'Business'},
    {'full': 'department', 'short': 'dept', 'category': 'Business'},
    {'full': 'quarter', 'short': 'qtr', 'category': 'Business'},
    {'full': 'revenue', 'short': 'rev', 'category': 'Business'},
    {'full': 'expenses', 'short': 'exp', 'category': 'Business'},
    {'full': 'marketing', 'short': 'mktg', 'category': 'Business'},
    {'full': 'human resources', 'short': 'HR', 'category': 'Business'},
    {'full': 'chief financial officer', 'short': 'CFO', 'category': 'Business'},
    {'full': 'chief executive officer', 'short': 'CEO', 'category': 'Business'},
    {'full': 'performance', 'short': 'perf', 'category': 'Business'},
    {'full': 'productivity', 'short': 'prod', 'category': 'Business'},
    {'full': 'communication', 'short': 'comm', 'category': 'Business'},
    {'full': 'collaboration', 'short': 'collab', 'category': 'Business'},
    {'full': 'customer', 'short': 'cust', 'category': 'Business'},
    {'full': 'customer relationship management', 'short': 'CRM', 'category': 'Business'},
    {'full': 'return on investment', 'short': 'ROI', 'category': 'Business'},
    {'full': 'key performance indicator', 'short': 'KPI', 'category': 'Business'},
    {'full': 'year', 'short': 'yr', 'category': 'General'},
    {'full': 'month', 'short': 'mo', 'category': 'General'},
    {'full': 'week', 'short': 'wk', 'category': 'General'},
    {'full': 'versus', 'short': 'vs', 'category': 'General'},
    {'full': 'etcetera', 'short': 'etc', 'category': 'General'},
    {'full': 'with', 'short': 'w/', 'category': 'General'},
    {'full': 'without', 'short': 'w/o', 'category': 'General'},
    {'full': 'because', 'short': 'b/c', 'category': 'General'},
    {'full': 'between', 'short': 'b/w', 'category': 'General'},
    {'full': 'for your information', 'short': 'fyi', 'category': 'General'},
    {'full': 'as soon as possible', 'short': 'asap', 'category': 'General'},
    {'full': 'please respond', 'short': 'rsvp', 'category': 'General'},
    {'full': 'artificial intelligence', 'short': 'AI', 'category': 'Academic'},
    {'full': 'machine learning', 'short': 'ML', 'category': 'Academic'},
    {'full': 'natural language processing', 'short': 'NLP', 'category': 'Academic'},
    {'full': 'authentication', 'short': 'auth', 'category': 'Academic'},
    {'full': 'prototype', 'short': 'proto', 'category': 'Academic'},
    {'full': 'information technology', 'short': 'IT', 'category': 'Academic'},
    {'full': 'user experience', 'short': 'UX', 'category': 'Academic'},
    {'full': 'World War II', 'short': 'WWII', 'category': 'Academic'},
    {'full': 'United Kingdom', 'short': 'UK', 'category': 'Academic'},
    {'full': 'Royal Air Force', 'short': 'RAF', 'category': 'Academic'},
    {'full': 'United States', 'short': 'US', 'category': 'Academic'},
  ];

  List<Map<String, dynamic>> get _currentAbbreviations {
    final category = _categories[_selectedCategoryIndex];
    
    print('DEBUG: Getting abbreviations for $category');
    
    // Get abbreviations from database
    final dbAbbreviations = StorageService.getAllAbbreviations();
    print('DEBUG: Loaded ${dbAbbreviations.length} abbreviations from database');
    
    // Combine hardcoded and database abbreviations
    List<Map<String, dynamic>> allAbbreviations = _hardcodedAbbreviations.map((abbr) => {
      ...abbr,
      'isCustom': false,
      'id': null,
    }).toList();
    
    // Add database abbreviations (mark as custom/deletable)
    for (var abbr in dbAbbreviations) {
      // Map enum categories back to user-facing names
      String displayCategory;
      switch (abbr.category) {
        case AbbreviationCategory.business:
          displayCategory = 'Business';
          break;
        case AbbreviationCategory.common:
          displayCategory = 'Academic';
          break;
        case AbbreviationCategory.custom:
          displayCategory = 'General';
          break;
      }
      
      allAbbreviations.add({
        'full': abbr.fullWord,
        'short': abbr.abbreviation,
        'category': displayCategory,
        'isCustom': abbr.isUserCreated,
        'id': abbr.id,
      });
    }
    
    print('DEBUG: Total abbreviations: ${allAbbreviations.length}');
    
    List<Map<String, dynamic>> filtered = allAbbreviations;
    
    // Filter by category if not 'All'
    if (category != 'All') {
      filtered = filtered.where((abbr) => abbr['category'] == category).toList();
      print('DEBUG: After category filter: ${filtered.length} abbreviations');
    }
    
    print('DEBUG: Final result: ${filtered.length} abbreviations');
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    print('DEBUG: AbbreviationsLearningScreen build() called');
    
    final abbreviations = _currentAbbreviations;
    
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Abbreviation Learning'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddAbbreviationDialog(),
            tooltip: 'Add Custom Abbreviation',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            // Category selector
            _buildCategorySelector(),
            
            const SizedBox(height: AppSpacing.spacing4),
            
            // Abbreviations list
            if (abbreviations.isEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.spacing6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.warning, color: Colors.red, size: 48),
                    const SizedBox(height: AppSpacing.spacing2),
                    const Text(
                      'No abbreviations found!',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    Text(
                      'Category: ${_categories[_selectedCategoryIndex]}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Show abbreviations
              ...abbreviations.map((abbr) => GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AbbreviationDetailScreen(
                        fullWord: abbr['full']!,
                        abbreviation: abbr['short']!,
                        category: abbr['category']!,
                      ),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: AppSpacing.spacing2),
                  padding: const EdgeInsets.all(AppSpacing.spacing3),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundSecondary,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                    border: Border.all(color: AppColors.textTertiary.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 3,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _getCategoryColor(abbr['category']!).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getCategoryIcon(abbr['category']!),
                        color: _getCategoryColor(abbr['category']!),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.spacing3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            abbr['full']!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '→ ${abbr['short']!}',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.primaryPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(abbr['category']!).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        abbr['category']!,
                        style: TextStyle(
                          fontSize: 12,
                          color: _getCategoryColor(abbr['category']!),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // Delete button removed for custom abbreviations
                  ],
                ),
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.spacing2),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.asMap().entries.map((entry) {
              final index = entry.key;
              final category = entry.value;
              final isSelected = index == _selectedCategoryIndex;
              
              return Container(
                margin: const EdgeInsets.only(right: AppSpacing.spacing2),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategoryIndex = index;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing4,
                      vertical: AppSpacing.spacing2,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? AppColors.primaryPurple
                          : AppColors.backgroundTertiary,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                      border: Border.all(
                        color: isSelected 
                            ? AppColors.primaryPurple
                            : AppColors.textTertiary,
                      ),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: isSelected 
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: isSelected 
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }


  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Business':
        return AppColors.successGreen;
      case 'Academic':
        return AppColors.infoBlue;
      case 'General':
        return AppColors.warningAmber;
      default:
        return AppColors.primaryPurple;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Business':
        return Icons.business;
      case 'Academic':
        return Icons.school;
      case 'General':
        return Icons.language;
      default:
        return Icons.category;
    }
  }

  void _showAddAbbreviationDialog() {
    final fullWordController = TextEditingController();
    final abbreviationController = TextEditingController();
    String selectedCategory = 'General';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.backgroundSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        ),
        title: Row(
          children: [
            Icon(
              Icons.add_circle,
              color: AppColors.primaryPurple,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.spacing2),
            const Text('Add Custom Abbreviation'),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Create your own abbreviation to speed up your note-taking!',
                    style: AppTypography.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  
                  // Full word input
                  TextField(
                    controller: fullWordController,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Full Word/Phrase',
                      hintText: 'e.g., presentation, budget review',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                      ),
                      prefixIcon: const Icon(Icons.text_fields),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing3),
                  
                  // Abbreviation input
                  TextField(
                    controller: abbreviationController,
                    onChanged: (value) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Abbreviation',
                      hintText: 'e.g., pres, budg',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                      ),
                      prefixIcon: const Icon(Icons.short_text),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing3),
                  
                  // Category selection
                  Text(
                    'Category',
                    style: AppTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                      ),
                      prefixIcon: const Icon(Icons.category),
                    ),
                    items: ['Business', 'Academic', 'General'].map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value!;
                      });
                    },
                  ),
                  
                  const SizedBox(height: AppSpacing.spacing3),
                  
                  // Preview section
                  if (fullWordController.text.isNotEmpty && abbreviationController.text.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.spacing3),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPurple.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                        border: Border.all(
                          color: AppColors.primaryPurple.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.preview,
                            color: AppColors.primaryPurple,
                            size: 16,
                          ),
                          const SizedBox(width: AppSpacing.spacing2),
                          Expanded(
                            child: Text(
                              'Preview: ${fullWordController.text} → ${abbreviationController.text}',
                              style: AppTypography.footnote.copyWith(
                                color: AppColors.primaryPurple,
                                fontWeight: FontWeight.w600,
                              ),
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
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: AppTypography.callout.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (fullWordController.text.isNotEmpty && abbreviationController.text.isNotEmpty) {
                _addCustomAbbreviation(
                  fullWordController.text,
                  abbreviationController.text,
                  selectedCategory,
                );
                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Added: ${fullWordController.text} → ${abbreviationController.text}'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Please fill in both fields'),
                    backgroundColor: AppColors.errorRed,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPurple,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              ),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addCustomAbbreviation(String fullWord, String abbreviation, String category) {
    // Convert string category to AbbreviationCategory enum
    AbbreviationCategory abbreviationCategory;
    switch (category) {
      case 'Business':
        abbreviationCategory = AbbreviationCategory.business;
        break;
      case 'Academic':
        abbreviationCategory = AbbreviationCategory.common;
        break;
      case 'General':
        abbreviationCategory = AbbreviationCategory.custom;
        break;
      default:
        abbreviationCategory = AbbreviationCategory.custom;
    }

    // Create and save the abbreviation using StorageService
    final newAbbreviation = Abbreviation.create(
      fullWord: fullWord,
      abbreviation: abbreviation,
      category: abbreviationCategory,
      description: 'Custom abbreviation added by user',
    );

    // Save to StorageService
    StorageService.saveAbbreviation(newAbbreviation);

    // Trigger UI update by calling setState
    setState(() {
      // No need to add to local list anymore - it will be loaded from database
    });

    print('DEBUG: Added abbreviation to StorageService: $fullWord -> $abbreviation');
  }

}
