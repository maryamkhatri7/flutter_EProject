
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/firestore_service.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  final FirestoreService _service = FirestoreService();

  final TextEditingController searchController =
      TextEditingController();

  String selectedCategory = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Format Firestore timestamp
  String formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;

      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';

      return '$day/$month/$year • $hour:$minute $period';
    }

    return 'Date unavailable';
  }

  // Category colors
  Color categoryColor(String category) {
    switch (category) {
      case 'Inventory':
        return Colors.blue;
      case 'Support':
        return Colors.orange;
      case 'Feedback':
        return Colors.teal;
      case 'Authentication':
        return Colors.green;
      case 'Settings':
        return Colors.indigo;
      default:
        return Colors.purple;
    }
  }

  // Category icons
  IconData categoryIcon(String category) {
    switch (category) {
      case 'Inventory':
        return Icons.inventory;
      case 'Support':
        return Icons.support_agent;
      case 'Feedback':
        return Icons.rate_review;
      case 'Authentication':
        return Icons.login;
      case 'Settings':
        return Icons.settings;
      default:
        return Icons.history;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Logs'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.streamActivities(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load activity logs:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final activities = snapshot.data ?? [];

          final query = searchController.text.toLowerCase();

          final filteredActivities = activities.where((activity) {
            final title =
                (activity['title'] ?? '').toString().toLowerCase();

            final description =
                (activity['description'] ?? '')
                    .toString()
                    .toLowerCase();

            final matchesSearch =
                title.contains(query) || description.contains(query);

            final matchesCategory = selectedCategory == 'All' ||
                activity['category'] == selectedCategory;

            return matchesSearch && matchesCategory;
          }).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Activity Overview',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: Color(0xFFEDE7F6),
                        child: Icon(
                          Icons.history,
                          color: Color(0xFF6750A4),
                          size: 27,
                        ),
                      ),

                      const SizedBox(width: 15),

                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activities.length.toString(),
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Total Activities',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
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
                  hintText: 'Search activities...',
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
                initialValue: selectedCategory,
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

              const SizedBox(height: 24),

              Text(
                'Recent Activities (${filteredActivities.length})',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              if (filteredActivities.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'No activities found in Firebase.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),

              ...filteredActivities.map((activity) {
                final category =
                    activity['category']?.toString() ?? 'Other';

                final color = categoryColor(category);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),

                    leading: CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(
                        categoryIcon(category),
                        color: color,
                      ),
                    ),

                    title: Text(
                      activity['title']?.toString() ??
                          'Untitled Activity',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),

                        Text(
                          activity['description']?.toString() ??
                              'No description',
                        ),

                        const SizedBox(height: 7),

                        Text(
                          'By: ${activity['actor'] ?? 'Admin'}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          formatDate(activity['createdAt']),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 8),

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
                            category,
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
          );
        },
      ),
    );
  }
}
