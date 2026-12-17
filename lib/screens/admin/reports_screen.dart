
import 'package:flutter/material.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String selectedPeriod = 'This Month';

  final List<Map<String, dynamic>> reports = [
    {
      'title': 'Sales Report',
      'description': 'Sales, revenue and order summary',
      'icon': Icons.receipt_long,
      'color': Colors.green,
      'details': [
        'Total Sales: Rs. 245,000',
        'Total Orders: 125',
        'Completed Orders: 110',
        'Pending Orders: 15',
      ],
    },
    {
      'title': 'Inventory Report',
      'description': 'Product and stock information',
      'icon': Icons.inventory_2,
      'color': Colors.blue,
      'details': [
        'Total Products: 48',
        'In Stock: 40',
        'Low Stock: 6',
        'Out of Stock: 2',
      ],
    },
    {
      'title': 'Customer Report',
      'description': 'Customer registrations and activity',
      'icon': Icons.people,
      'color': Colors.orange,
      'details': [
        'Total Customers: 86',
        'New Customers: 12',
        'Returning Customers: 74',
      ],
    },
    {
      'title': 'Support Report',
      'description': 'Customer support ticket summary',
      'icon': Icons.support_agent,
      'color': Colors.purple,
      'details': [
        'Total Tickets: 30',
        'Pending: 5',
        'In Progress: 8',
        'Resolved: 17',
      ],
    },
  ];

  void showReport(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final details = report['details'] as List<String>;

        return AlertDialog(
          title: Text(report['title']),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Report Period: $selectedPeriod',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                ...details.map((detail) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(detail)),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports Management'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Reports Center',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'View and review your business reports.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 20),

          const Text(
            'Select Report Period',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: selectedPeriod,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.calendar_month),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'This Week',
                child: Text('This Week'),
              ),
              DropdownMenuItem(
                value: 'This Month',
                child: Text('This Month'),
              ),
              DropdownMenuItem(
                value: 'This Year',
                child: Text('This Year'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedPeriod = value;
                });
              }
            },
          ),

          const SizedBox(height: 24),

          const Text(
            'Available Reports',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          ...reports.map((report) {
            final color = report['color'] as Color;

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor:
                              color.withValues(alpha: 0.12),
                          child: Icon(
                            report['icon'] as IconData,
                            color: color,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                report['title'] as String,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                report['description'] as String,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => showReport(report),
                        icon: const Icon(Icons.visibility),
                        label: const Text('View Report'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 15),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 30,
                    color: Color(0xFF6750A4),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Report Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Selected period: $selectedPeriod\n'
                    'Reports currently contain sample data.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
