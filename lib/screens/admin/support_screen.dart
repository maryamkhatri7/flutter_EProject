
import 'package:flutter/material.dart';
import 'tickets_screen.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  static const Color primary = Color(0xFF6750A4);

  final List<Map<String, String>> tickets = const [
    {
      'id': 'TKT-001',
      'name': 'Ali Ahmed',
      'subject': 'Order not delivered',
      'status': 'Pending',
      'date': '17 Dec 2026',
    },
    {
      'id': 'TKT-002',
      'name': 'Sara Khan',
      'subject': 'Payment issue',
      'status': 'Resolved',
      'date': '16 Dec 2026',
    },
    {
      'id': 'TKT-003',
      'name': 'Ahmed Raza',
      'subject': 'Product replacement',
      'status': 'In Progress',
      'date': '15 Dec 2026',
    },
  ];

  Color statusColor(String status) {
    if (status == 'Resolved') return Colors.green;
    if (status == 'Pending') return Colors.orange;
    return Colors.blue;
  }

  void openTickets(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TicketsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending = tickets
        .where((ticket) => ticket['status'] == 'Pending')
        .length;

    final resolved = tickets
        .where((ticket) => ticket['status'] == 'Resolved')
        .length;

    final inProgress = tickets
        .where((ticket) => ticket['status'] == 'In Progress')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Support'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),

      body: ListView(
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
                'Resolved',
                resolved.toString(),
                Icons.check_circle,
                Colors.green,
              ),
              _statCard(
                'In Progress',
                inProgress.toString(),
                Icons.autorenew,
                Colors.blue,
              ),
            ],
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => openTickets(context),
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

          ...tickets.map((ticket) {
            final status = ticket['status']!;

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
                  ticket['name']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    Text(ticket['subject']!),
                    Text(ticket['id']!),
                    Text(ticket['date']!),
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

                onTap: () => openTickets(context),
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
