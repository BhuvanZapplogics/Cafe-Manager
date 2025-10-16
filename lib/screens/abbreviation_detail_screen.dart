import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AbbreviationDetailScreen extends StatelessWidget {
  final String fullWord;
  final String abbreviation;
  final String category;

  const AbbreviationDetailScreen({
    super.key,
    required this.fullWord,
    required this.abbreviation,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Abbreviation Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.spacing4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main abbreviation card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.spacing6),
              decoration: BoxDecoration(
                color: AppColors.backgroundSecondary,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                border: Border.all(color: _getCategoryColor(category).withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(category).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Icon(
                      _getCategoryIcon(category),
                      color: _getCategoryColor(category),
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.spacing4),
                  Text(
                    fullWord,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing2),
                  Text(
                    '→ $abbreviation',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _getCategoryColor(category),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.spacing3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.spacing3,
                      vertical: AppSpacing.spacing1,
                    ),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(category).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                    ),
                    child: Text(
                      category,
                      style: TextStyle(
                        color: _getCategoryColor(category),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppSpacing.spacing6),
            
            // Why this abbreviation section
            _buildSection(
              'Why This Abbreviation?',
              _getAbbreviationExplanation(fullWord, abbreviation, category),
              Icons.lightbulb_outline,
              AppColors.warningAmber,
            ),
            
            const SizedBox(height: AppSpacing.spacing4),
            
            // Usage examples section
            _buildSection(
              'Usage Examples',
              _getUsageExamples(fullWord, abbreviation),
              Icons.assignment,
              AppColors.infoBlue,
            ),
            
            const SizedBox(height: AppSpacing.spacing4),
            
            // Tips section
            _buildSection(
              'Pro Tips',
              _getProTips(fullWord, abbreviation, category),
              Icons.star_outline,
              AppColors.successGreen,
            ),
            
            const SizedBox(height: AppSpacing.spacing4),
            
            // Score impact section
            _buildSection(
              'Score Impact',
              _getScoreImpact(fullWord, abbreviation),
              Icons.trending_up,
              AppColors.primaryPurple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.spacing4),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.spacing2),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.spacing3),
          Text(
            content,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  String _getAbbreviationExplanation(String full, String short, String category) {
    final explanations = {
      'meeting': 'Shortened from "meeting" to "mtg" - this saves 5 characters and is universally recognized in business contexts. The abbreviation follows the pattern of removing vowels and keeping consonants.',
      'project': 'Reduced from "project" to "proj" - saves 4 characters while maintaining clarity. This abbreviation is commonly used in project management and development contexts.',
      'budget': 'Condensed from "budget" to "budg" - saves 3 characters. This abbreviation is frequently used in financial planning and business meetings.',
      'manager': 'Shortened from "manager" to "mgr" - saves 4 characters. This is a standard business abbreviation used across industries.',
      'department': 'Reduced from "department" to "dept" - saves 7 characters! This is one of the most efficient abbreviations, commonly used in organizational contexts.',
      'quarter': 'Shortened from "quarter" to "qtr" - saves 4 characters. Essential for financial reporting and business planning discussions.',
      'year': 'Condensed from "year" to "yr" - saves 3 characters. One of the most basic and essential time abbreviations.',
      'month': 'Shortened from "month" to "mo" - saves 4 characters. Commonly used in scheduling and planning contexts.',
      'week': 'Reduced from "week" to "wk" - saves 3 characters. Essential for time-based planning and scheduling.',
      'artificial intelligence': 'Shortened to "AI" - saves 22 characters! This is one of the most impactful abbreviations, saving significant space while being universally understood.',
      'machine learning': 'Condensed to "ML" - saves 16 characters. Essential in tech contexts where this term is frequently used.',
      'natural language processing': 'Shortened to "NLP" - saves 29 characters! Incredibly efficient for a complex technical term.',
      'authentication': 'Reduced to "auth" - saves 9 characters. Commonly used in security and login contexts.',
      'prototype': 'Shortened to "proto" - saves 5 characters. Frequently used in development and design contexts.',
      'information technology': 'Condensed to "IT" - saves 20 characters! One of the most efficient abbreviations in the tech industry.',
      'user experience': 'Shortened to "UX" - saves 14 characters. Essential in design and product development contexts.',
      'customer relationship management': 'Condensed to "CRM" - saves 31 characters! Extremely efficient for a complex business term.',
      'return on investment': 'Shortened to "ROI" - saves 16 characters. Critical abbreviation in business and finance contexts.',
      'key performance indicator': 'Condensed to "KPI" - saves 23 characters! Essential for business metrics and reporting.',
      'chief executive officer': 'Shortened to "CEO" - saves 20 characters. Standard corporate hierarchy abbreviation.',
      'chief financial officer': 'Condensed to "CFO" - saves 20 characters. Standard corporate finance abbreviation.',
    };

    return explanations[full.toLowerCase()] ?? 
           'This abbreviation saves space while maintaining clarity. It follows common abbreviation patterns used in ${category.toLowerCase()} contexts to improve note-taking efficiency.';
  }

  String _getUsageExamples(String full, String short) {
    final examples = {
      'meeting': '• "Schedule mtg for 3 PM"\n• "Budget mtg cancelled"\n• "Team mtg notes: focus on Q4 goals"',
      'project': '• "New proj timeline: 6 weeks"\n• "Proj kickoff scheduled"\n• "Proj status: on track"',
      'budget': '• "Q3 budg approved"\n• "Budg review meeting"\n• "Marketing budg increased"',
      'manager': '• "Contact mgr for approval"\n• "Mgr feedback received"\n• "Team mgr meeting"',
      'department': '• "HR dept update"\n• "Marketing dept goals"\n• "IT dept resources"',
      'quarter': '• "Q3 results strong"\n• "Q4 planning session"\n• "Q1 qtr goals"',
      'year': '• "2024 yr review"\n• "Next yr budget"\n• "End of yr summary"',
      'month': '• "Next mo planning"\n• "Last mo results"\n• "This mo focus"',
      'week': '• "Next wk deadline"\n• "This wk priorities"\n• "End of wk review"',
      'artificial intelligence': '• "AI implementation plan"\n• "AI tools evaluation"\n• "AI impact assessment"',
      'machine learning': '• "ML model training"\n• "ML algorithm selection"\n• "ML performance metrics"',
      'customer relationship management': '• "CRM system upgrade"\n• "CRM data analysis"\n• "CRM user training"',
      'return on investment': '• "ROI calculation needed"\n• "ROI analysis complete"\n• "ROI target: 15%"',
      'key performance indicator': '• "KPI dashboard update"\n• "KPI targets met"\n• "KPI review meeting"',
    };

    return examples[full.toLowerCase()] ?? 
           '• "Use $short in business notes"\n• "Replace "$full" with "$short""\n• "Practice using $short consistently"';
  }

  String _getProTips(String full, String short, String category) {
    if (category == 'Business') {
      return '• Use consistently in all business communications\n• Perfect for meeting notes and emails\n• Helps meet brevity goals in note-taking\n• Increases your note-taking speed significantly';
    } else if (category == 'Academic') {
      return '• Essential for technical documentation\n• Saves time in research notes\n• Improves readability of complex concepts\n• Standard in academic and professional writing';
    } else {
      return '• Use in everyday note-taking\n• Helps build abbreviation habits\n• Improves overall note-taking efficiency\n• Makes notes more scannable and concise';
    }
  }

  String _getScoreImpact(String full, String short) {
    final charSaved = full.length - short.length;
    final percentSaved = ((charSaved / full.length) * 100).round();
    
    return 'Using "$short" instead of "$full" saves $charSaved characters ($percentSaved% reduction). This directly improves your brevity score, which accounts for 30% of your total note-taking score. More abbreviations = higher scores!';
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
}
