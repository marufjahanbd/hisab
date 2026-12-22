import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TipsScreen extends StatelessWidget {
  const TipsScreen({super.key});

  static const List<Map<String, String>> _articles = [
    {
      'tag': 'Budgeting',
      'title': '50/30/20 Rule for Monthly Income',
      'summary':
          'Allocate 50% to needs, 30% to wants, and 20% directly to your Savings Goals.',
      'body':
          'The 50/30/20 rule is a simple framework to balance daily expenses and long-term savings. Use the Budget module in Hisab to set monthly limits for Needs and Wants, and move 20% into your Savings Goals at the start of each month.',
    },
    {
      'tag': 'Small Business',
      'title': 'Managing Shop Baki (Credit) Smoothly',
      'summary':
          'Record every credit sale immediately and send polite weekly reminders.',
      'body':
          'Unrecorded credit (baki) is one of the biggest cash-flow leaks for small shops. Use the Baki Shop module to log every customer due and mark partial payments as soon as they arrive.',
    },
    {
      'tag': 'Debt Free',
      'title': 'Snowball vs Avalanche Debt Payoff',
      'summary':
          'Clear small payables first for momentum, or high-cost dues first to save money.',
      'body':
          'Track both Payable (what you owe) and Receivable (what others owe you) in the Debt & Owed module. Keeping them separated from your daily cash flow gives you a true picture of your net worth.',
    },
    {
      'tag': 'Saving',
      'title': 'Build a 3-Month Emergency Fund',
      'summary':
          'Start small—even ৳500 a week builds security over a year.',
      'body':
          'Unexpected medical or family expenses can disrupt your monthly budget. Create an "Emergency Fund" goal in Savings and add small amounts whenever you have surplus cash.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          const Text(
            'Tips & Guides',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Practical personal & business finance habits',
            style: TextStyle(color: Theme.of(context).hintColor),
          ),
          const SizedBox(height: 16),
          ..._articles.map((a) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  builder: (ctx) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Chip(label: Text(a['tag']!)),
                        const SizedBox(height: 8),
                        Text(
                          a['title']!,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          a['body']!,
                          style: const TextStyle(fontSize: 15, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.emerald.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          a['tag']!,
                          style: const TextStyle(
                            color: AppTheme.emerald,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        a['title']!,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        a['summary']!,
                        style: TextStyle(color: Theme.of(context).hintColor),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
