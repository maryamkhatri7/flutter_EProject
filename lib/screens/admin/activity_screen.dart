
import 'package:flutter/material.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedCategory = 'All';

  final List<Map<String, dynamic>> activities = [
    {
      'title': 'Admin logged in',
      'description': 'Admin accessed the dashboard.',
      'category': 'Authentication',
      'date': '18 Dec 2026',
      'time': '10:30 AM',
      'icon': Icons.login,
      'color': Colors.green,
    },
    {
      'title': 'New product added',
      'description': 'A new product was added to inventory.',
      'category': 'Inventory',
      'date': '18 Dec 2026',
      'time': '10:15 AM',
      'icon': Icons.add_box,
      'color': Colors.blue,
    },
    {
      'title': 'Inventory updated',
      'description': 'Product stock information was updated.',
      'category': 'Inventory',
      'date': '18 Dec 2026',
      'time': '09:45 AM',
      'icon': Icons.inventory,
      'color': Colors.purple,
    },
    {
      'title': 'Support ticket reviewed',
      'description': 'A customer support ticket was reviewed.',
      'category': 'Support',
      'date': '17 Dec 2026',
      'time': '04:20 PM',
      'icon': Icons.support_agent,
      'color': Colors.orange,
    },
    {
      'title': 'Customer feedback checked',
      'description': 'Customer feedback was viewed.',
      'category': 'Feedback',
      'date': '17 Dec 2026',
      'time': '02:10 PM',
      'icon': Icons.rate_review,
      'color': Colors.teal,
    },
    {
      'title': 'Admin settings updated',
      'description': 'Notification preferences were changed.',
      'category': 'Settings',
      'date': '16 Dec 2026',
      'time': '11:45 AM',
      'icon': Icons.settings,
      'color': Colors.indigo,
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredActivities {
    return activities.where((activity) {
      final query = searchController.text.toLowerCase();

      final matchesSearch =
          activity['title'].toString().toLowerCase().contains(query) ||
          activity['description']
              .toString()
              .toLowerCase()
              .contains(query);

      final matchesCategory = selectedCategory == 'All' ||
          activity['category'] == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final displayedActivities = filteredActivities;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Logs'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Activity Overview',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Monitor recent activities in BabyShopHub Admin Panel.',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 20),

          _overviewCard(
            'Total Activities',
            activities.length.toString(),
            Icons.history,
            Colors.purple,
          ),

          const SizedBox(height: 24),

          const Text(
            'Search Activities',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Search activity...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  setState(() {});
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            value: selectedCategory,
            decoration: const InputDecoration(
              labelText: 'Filter by Category',
              prefixIcon: Icon(Icons.filter_list),
            ),
            items: const [
              DropdownMenuItem(
                value: 'All',
                child: Text('All Activities'),
              ),
              DropdownMenuItem(
                value: 'Authentication',
                child: Text('Authentication'),
              ),
              DropdownMenuItem(
                value: 'Inventory',
                child: Text('Inventory'),
              ),
              DropdownMenuItem(
                value: 'Support',
                child: Text('Support'),
              ),
              DropdownMenuItem(
                value: 'Feedback',
                child: Text('Feedback'),
              ),
              DropdownMenuItem(
                value: 'Settings',
                child: Text('Settings'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedCategory = value;
                });
              }
            },
          ),

          const SizedBox(height: 25),

          Text(
            'Recent Activities (${displayedActivities.length})',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          if (displayedActivities.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text('No activities found.'),
              ),
            ),

          ...displayedActivities.map((activity) {
            final color = activity['color'] as Color;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),

                leading: CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Icon(
                    activity['icon'] as IconData,
                    color: color,
                  ),
                ),

                title: Text(
                  activity['title'] as String,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),

                    Text(activity['description'] as String),

                    const SizedBox(height: 7),

                    Text(
                      '${activity['date']} • ${activity['time']}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        activity['category'] as String,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                isThreeLine: true,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _overviewCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color, size: 27),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
