// lib/features/admin/presentation/widgets/dashboard_card.dart
import 'package:flutter/material.dart';
import 'package:hairsaloon/core/themes/themes.dart';

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle; // NEW: Optional subtitle
  final Color? backgroundColor; // NEW: Optional background color
  const DashboardCard({
    required this.title, 
    required this.value, 
    this.subtitle,
    this.backgroundColor,
    super.key
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white, // Use custom background if provided
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.surface,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.hint,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
            ),
            const SizedBox(height: 4),
            
            // Value
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            
            // Subtitle (only if provided)
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.hint,
                      fontSize: 11,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}