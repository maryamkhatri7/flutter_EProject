
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/firestore_service.dart';
import 'tickets_screen.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static const Color primary = Color(0xFF6750A4);

  static final FirestoreService _service = FirestoreService();
  Color statusColor(String status) {
    switch (status) {
      case 'Resolved':
        return Colors.green;
      case 'In Progress':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  String formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }
    return 'Recently created';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Support'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.streamTickets(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Could not load support tickets:\n${snapshot.error}',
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

          final tickets = snapshot.data ?? [];

          final pending = tickets
              .where((t) => t['status'] == 'Pending')
              .length;

          final resolved = tickets
              .where((t) => t['status'] == 'Resolved')
              .length;

          final inProgress = tickets
              .where((t) => t['status'] == 'In Progress')
              .length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Support Overview',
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
                    'Total Tickets',
                    tickets.length.toString(),
                    Icons.confirmation_number,
                    Colors.purple,
                  ),
                  _statCard(
                    'Pending',
                    pending.toString(),
                    Icons.pending_actions,
                    Colors.orange,
                  ),
                  _statCard(
                    'In Progress',
                    inProgress.toString(),
                    Icons.autorenew,
                    Colors.blue,
                  ),
                  _statCard(
                    'Resolved',
                    resolved.toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TicketsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.confirmation_number),
                  label: const Text('Manage All Tickets'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),

              const SizedBox(height: 26),

              const Text(
                'Recent Customer Queries',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (tickets.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text(
                      'No customer tickets available yet.',
                    ),
                  ),
                ),

              ...tickets.map((ticket) {
                final status =
                    ticket['status']?.toString() ?? 'Pending';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),

                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFEDE7F6),
                      child: Icon(
                        Icons.person,
                        color: primary,
                      ),
                    ),

                    title: Text(
                      ticket['name']?.toString() ?? 'Unknown Customer',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text(
                          ticket['subject']?.toString() ?? 'No subject',
                        ),
                        Text(
                          formatDate(ticket['createdAt']),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Status: $status',
                          style: TextStyle(
                            color: statusColor(status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    isThreeLine: true,

                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),

                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TicketsScreen(),
                        ),
                      );
                    },
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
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
              Icon(icon, color: color, size: 27),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 23,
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
      ),
    );
  }
}
