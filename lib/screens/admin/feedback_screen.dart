
import 'package:flutter/material.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedFilter = 'All';

  final List<Map<String, dynamic>> feedbackList = [
    {
      'id': 'FDB-001',
      'name': 'Ali Ahmed',
      'email': 'ali@gmail.com',
      'rating': 5,
      'message': 'Excellent products and fast delivery!',
      'date': '17 Dec 2026',
      'status': 'New',
    },
    {
      'id': 'FDB-002',
      'name': 'Sara Khan',
      'email': 'sara@gmail.com',
      'rating': 4,
      'message': 'Good quality products. Great experience.',
      'date': '16 Dec 2026',
      'status': 'Reviewed',
    },
    {
      'id': 'FDB-003',
      'name': 'Ahmed Raza',
      'email': 'ahmed@gmail.com',
      'rating': 3,
      'message': 'Delivery was a little late.',
      'date': '15 Dec 2026',
      'status': 'New',
    },
    {
      'id': 'FDB-004',
      'name': 'Ayesha Malik',
      'email': 'ayesha@gmail.com',
      'rating': 5,
      'message': 'Very helpful customer support!',
      'date': '14 Dec 2026',
      'status': 'Reviewed',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredFeedback {
    return feedbackList.where((item) {
      final query = searchController.text.toLowerCase();

      final matchesSearch =
          item['name'].toString().toLowerCase().contains(query) ||
          item['message'].toString().toLowerCase().contains(query) ||
          item['id'].toString().toLowerCase().contains(query);

      final matchesFilter = selectedFilter == 'All' ||
          item['status'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  void markReviewed(Map<String, dynamic> item) {
    setState(() {
      item['status'] = 'Reviewed';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Feedback marked as reviewed.'),
      ),
    );
  }

  void showDetails(Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(item['id']),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customer: ${item['name']}'),
                const SizedBox(height: 8),
                Text('Email: ${item['email']}'),
                const SizedBox(height: 8),
                Text('Date: ${item['date']}'),
                const SizedBox(height: 12),
                const Text(
                  'Customer Rating',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      index < (item['rating'] as int)
                          ? Icons.star
                          : Icons.star_border,
                      color: Colors.orange,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Customer Comment',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(item['message']),
                const SizedBox(height: 12),
                Text('Status: ${item['status']}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            if (item['status'] == 'New')
              ElevatedButton(
                onPressed: () {
                  markReviewed(item);
                  Navigator.pop(dialogContext);
                },
                child: const Text('Mark Reviewed'),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final newCount = feedbackList
        .where((item) => item['status'] == 'New')
        .length;

    final reviewedCount = feedbackList
        .where((item) => item['status'] == 'Reviewed')
        .length;

    final displayedFeedback = filteredFeedback;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback Management'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Feedback Overview',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _statCard(
                'Total Feedback',
                feedbackList.length.toString(),
                Colors.purple,
              ),
              _statCard(
                'New Feedback',
                newCount.toString(),
                Colors.orange,
              ),
              _statCard(
                'Reviewed',
                reviewedCount.toString(),
                Colors.green,
              ),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            'Customer Reviews',
            style: TextStyle(
              fontSize: 20,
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
              hintText: 'Search customer or feedback...',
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

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: selectedFilter,
            decoration: const InputDecoration(
              labelText: 'Filter Feedback',
              prefixIcon: Icon(Icons.filter_list),
            ),
            items: const [
              DropdownMenuItem(
                value: 'All',
                child: Text('All Feedback'),
              ),
              DropdownMenuItem(
                value: 'New',
                child: Text('New'),
              ),
              DropdownMenuItem(
                value: 'Reviewed',
                child: Text('Reviewed'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedFilter = value;
                });
              }
            },
          ),

          const SizedBox(height: 16),

          if (displayedFeedback.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text('No feedback found.'),
              ),
            ),

          ...displayedFeedback.map((item) {
            final status = item['status'] as String;
            final rating = item['rating'] as int;

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0xFFEDE7F6),
                          child: Icon(
                            Icons.person,
                            color: Color(0xFF6750A4),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                item['id'],
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Chip(
                          label: Text(
                            status,
                            style: TextStyle(
                              color: status == 'Reviewed'
                                  ? Colors.green
                                  : Colors.orange,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: List.generate(
                        5,
                        (index) => Icon(
                          index < rating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.orange,
                          size: 19,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(item['message']),

                    const SizedBox(height: 8),

                    Text(
                      item['date'],
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),

                    const Divider(height: 24),

                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => showDetails(item),
                          icon: const Icon(Icons.visibility),
                          label: const Text('View Details'),
                        ),

                        const Spacer(),

                        if (status == 'New')
                          TextButton(
                            onPressed: () => markReviewed(item),
                            child: const Text('Mark Reviewed'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    Color color,
  ) {
    return SizedBox(
      width: 155,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 5),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}
