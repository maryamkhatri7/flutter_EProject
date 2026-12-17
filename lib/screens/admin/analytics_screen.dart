
import 'package:flutter/material.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String selectedPeriod = 'Monthly';

  final Map<String, List<double>> salesData = {
    'Weekly': [25, 40, 30, 65, 45, 80, 55],
    'Monthly': [40, 65, 50, 80, 60, 95],
    'Yearly': [45, 55, 65, 50, 75, 90],
  };

  final Map<String, List<String>> labels = {
    'Weekly': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    'Monthly': ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
    'Yearly': ['2021', '2022', '2023', '2024', '2025', '2026'],
  };

  List<double> get currentSales => salesData[selectedPeriod]!;

  List<String> get currentLabels => labels[selectedPeriod]!;

  @override
  Widget build(BuildContext context) {
    final maxSales = currentSales.reduce(
      (a, b) => a > b ? a : b,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Business Performance',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Monitor your BabyShopHub business activity.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 20),

          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _metricCard(
                'Total Sales',
                'Rs. 245,000',
                Icons.currency_rupee,
                Colors.green,
                '+12%',
              ),
              _metricCard(
                'Orders',
                '125',
                Icons.shopping_bag,
                Colors.blue,
                '+8%',
              ),
              _metricCard(
                'Customers',
                '86',
                Icons.people,
                Colors.orange,
                '+15%',
              ),
              _metricCard(
                'Products',
                '48',
                Icons.inventory_2,
                Colors.purple,
                'Active',
              ),
            ],
          ),

          const SizedBox(height: 28),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Sales Performance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              SizedBox(
                width: 125,
                child: DropdownButtonFormField<String>(
                  value: selectedPeriod,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Weekly',
                      child: Text('Weekly'),
                    ),
                    DropdownMenuItem(
                      value: 'Monthly',
                      child: Text('Monthly'),
                    ),
                    DropdownMenuItem(
                      value: 'Yearly',
                      child: Text('Yearly'),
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
              ),
            ],
          ),

          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sales Activity',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    height: 210,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(
                        currentSales.length,
                        (index) {
                          final sales = currentSales[index];

                          final barHeight =
                              (sales / maxSales) * 145;

                          return Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  sales.toInt().toString(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Container(
                                  width: 25,
                                  height: barHeight,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6750A4),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  currentLabels[index],
                                  style: const TextStyle(
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Divider(),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.circle,
                        color: Color(0xFF6750A4),
                        size: 12,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Sales performance (sample index)',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Business Insights',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _insightCard(
            Icons.trending_up,
            'Sales Growth',
            'Sales performance increased in the sample data.',
            Colors.green,
          ),

          _insightCard(
            Icons.people_alt,
            'Customer Activity',
            'Customer statistics are available in the overview.',
            Colors.blue,
          ),

          _insightCard(
            Icons.inventory,
            'Inventory Status',
            'Monitor stock levels to manage product availability.',
            Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _metricCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String trend,
  ) {
    return SizedBox(
      width: 155,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 12),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 7),
              Text(
                trend,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _insightCard(
    IconData icon,
    String title,
    String description,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
      ),
    );
  }
}
