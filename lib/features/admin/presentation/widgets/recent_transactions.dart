import 'package:flutter/material.dart';
import 'package:hairsaloon/core/themes/themes.dart';

class RecentTransactions extends StatelessWidget {
  final List<Map<String, dynamic>> transactions;
  const RecentTransactions({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Transactions',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
            ),
            const Divider(height: 24, thickness: 1, color: AppColors.surface),
            ...transactions.map((t) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: ListTile(
                    dense: false,
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.secondary,
                      radius: 20,
                      // Use a service-related icon
                      child: Icon(Icons.cut, color: Colors.white, size: 20), 
                    ),
                    title: Text(
                      t['service'],
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      t['date'],
                      style: const TextStyle(color: AppColors.hint),
                    ),
                    trailing: Text(
                      '\$${t['amount']}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                )),
            if (transactions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'No recent transactions available.',
                  style: TextStyle(color: AppColors.hint),
                ),
              )
          ],
        ),
      ),
    );
  }
}