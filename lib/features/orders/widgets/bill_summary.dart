import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/database/models/order.dart';
import '../../../shared/providers/app_provider.dart';

class BillSummary extends StatelessWidget {
  final List<OrderItem> items;
  final String customerName;
  final String customerNotes;
  final Function(String) onNameChanged;
  final Function(String) onNotesChanged;

  const BillSummary({
    super.key,
    required this.items,
    required this.customerName,
    required this.customerNotes,
    required this.onNameChanged,
    required this.onNotesChanged,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = items.fold(0.0, (sum, item) => sum + item.total);
    final total = subtotal; // No tax

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Customer Name
        const Text(
          'Customer Name *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: customerName,
          onChanged: onNameChanged,
          decoration: const InputDecoration(
            labelText: 'Customer name',
            hintText: 'Enter customer name (required)',
            prefixIcon: Icon(Icons.person, color: AppColors.primary),
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
          ),
          maxLines: 1,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Customer name is required';
            }
            return null;
          },
        ),
        
        const SizedBox(height: 16),
        
        // Customer Notes
        const Text(
          'Customer Notes',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: customerNotes,
          onChanged: onNotesChanged,
          decoration: const InputDecoration(
            labelText: 'Special instructions...',
            hintText: 'e.g., Extra hot, No sugar, Takeaway',
            prefixIcon: Icon(Icons.note, color: AppColors.primary),
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
          maxLines: 2,
        ),
        
        const SizedBox(height: 20),
        
        // Bill Summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              // Total
              Row(
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(
                      fontSize: 18,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    CurrencyFormatter.format(total, context.read<AppProvider>().currency),
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
