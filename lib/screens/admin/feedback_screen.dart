
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/firestore_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final FirestoreService _service = FirestoreService();
  final TextEditingController searchController =
      TextEditingController();

  String selectedFilter = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Format Firestore date
  String formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }

    return 'Recently submitted';
  }

  // Mark feedback as reviewed
  Future<void> markReviewed(String feedbackId) async {
    try {
      await _service.markFeedbackReviewed(feedbackId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feedback marked as reviewed.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update feedback: $error'),
        ),
      );
    }
  }

  // Delete feedback
  Future<void> deleteFeedback(
    Map<String, dynamic> item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Feedback?'),
          content: const Text(
            'Are you sure you want to delete this feedback?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await _service.deleteFeedback(item['id'] as String);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feedback deleted successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete feedback: $error'),
        ),
      );
    }
  }

  // View feedback details
  void showDetails(Map<String, dynamic> item) {
    final rating = (item['rating'] as num?)?.toInt() ?? 0;
    final status = item['status']?.toString() ?? 'New';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Feedback Details'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Feedback ID: ${item['id']}'),
                const SizedBox(height: 10),

                Text('Customer: ${item['name'] ?? 'Unknown'}'),
                const SizedBox(height: 8),

                Text('Email: ${item['email'] ?? 'Not provided'}'),
                const SizedBox(height: 12),

                const Text(
                  'Customer Rating',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      index < rating
                          ? Icons.star
                          : Icons.star_border,
                      color: Colors.orange,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Customer Comment',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(item['message']?.toString() ?? 'No message'),

                const SizedBox(height: 12),

                Text('Date: ${formatDate(item['createdAt'])}'),

                const SizedBox(height: 8),

                Text('Status: $status'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            if (status == 'New')
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  markReviewed(item['id'] as String);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback Management'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.streamFeedback(),

        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load feedback:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState ==
                  ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final feedbackList = snapshot.data ?? [];

          final newCount = feedbackList
              .where((item) => item['status'] == 'New')
              .length;

          final reviewedCount = feedbackList
              .where((item) => item['status'] == 'Reviewed')
              .length;

          final totalRating = feedbackList.fold<int>(
            0,
            (sum, item) =>
                sum + ((item['rating'] as num?)?.toInt() ?? 0),
          );

          final averageRating = feedbackList.isEmpty
              ? 0.0
              : totalRating / feedbackList.length;

          final query = searchController.text.toLowerCase();

          final filteredFeedback = feedbackList.where((item) {
            final name =
                (item['name'] ?? '').toString().toLowerCase();

            final message =
                (item['message'] ?? '').toString().toLowerCase();

            final id =
                (item['id'] ?? '').toString().toLowerCase();

            final matchesSearch = name.contains(query) ||
                message.contains(query) ||
                id.contains(query);

            final matchesFilter = selectedFilter == 'All' ||
                item['status'] == selectedFilter;

            return matchesSearch && matchesFilter;
          }).toList();

          return ListView(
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

                  _statCard(
                    'Average Rating',
                    '${averageRating.toStringAsFixed(1)} / 5',
                    Colors.amber,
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
                initialValue: selectedFilter,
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

              Text(
                'Customer Reviews (${filteredFeedback.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (filteredFeedback.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'No feedback found in Firebase.',
                    ),
                  ),
                ),

              ...filteredFeedback.map((item) {
                final status =
                    item['status']?.toString() ?? 'New';

                final rating =
                    (item['rating'] as num?)?.toInt() ?? 0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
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
                                    item['name']?.toString() ??
                                        'Unknown Customer',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),

                                  Text(
                                    'ID: ${item['id']}',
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
                              backgroundColor:
                                  (status == 'Reviewed'
                                          ? Colors.green
                                          : Colors.orange)
                                      .withValues(alpha: 0.12),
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

                        Text(
                          item['message']?.toString() ??
                              'No comment',
                        ),

                        const SizedBox(height: 8),

                        Text(
                          formatDate(item['createdAt']),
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
                              label: const Text('Details'),
                            ),

                            const Spacer(),

                            if (status == 'New')
                              TextButton(
                                onPressed: () => markReviewed(
                                  item['id'] as String,
                                ),
                                child: const Text('Mark Reviewed'),
                              ),

                            IconButton(
                              tooltip: 'Delete Feedback',
                              onPressed: () => deleteFeedback(item),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),

              const SizedBox(height: 20),
            ],
          );
        },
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
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
