
import 'package:flutter/material.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedFilter = 'All';

  final List<Map<String, dynamic>> tickets = [
    {
      'id': 'TKT-001',
      'name': 'Ali Ahmed',
      'email': 'ali@gmail.com',
      'subject': 'Order not delivered',
      'message': 'My order has not arrived yet. Please check my order.',
      'status': 'Pending',
      'date': '17 Dec 2026',
    },
    {
      'id': 'TKT-002',
      'name': 'Sara Khan',
      'email': 'sara@gmail.com',
      'subject': 'Payment issue',
      'message': 'My payment was deducted but order is not confirmed.',
      'status': 'Resolved',
      'date': '16 Dec 2026',
    },
    {
      'id': 'TKT-003',
      'name': 'Ahmed Raza',
      'email': 'ahmed@gmail.com',
      'subject': 'Product replacement',
      'message': 'I received a damaged product. I need a replacement.',
      'status': 'In Progress',
      'date': '15 Dec 2026',
    },
    {
      'id': 'TKT-004',
      'name': 'Ayesha Malik',
      'email': 'ayesha@gmail.com',
      'subject': 'Wrong product received',
      'message': 'I received a different product from my order.',
      'status': 'Pending',
      'date': '14 Dec 2026',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Resolved':
        return Colors.green;
      case 'In Progress':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  List<Map<String, dynamic>> get filteredTickets {
    return tickets.where((ticket) {
      final query = searchController.text.toLowerCase();

      final matchesSearch =
          ticket['name'].toString().toLowerCase().contains(query) ||
          ticket['id'].toString().toLowerCase().contains(query) ||
          ticket['subject'].toString().toLowerCase().contains(query);

      final matchesFilter = selectedFilter == 'All' ||
          ticket['status'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  void updateStatus(int index, String status) {
    setState(() {
      final ticket = filteredTickets[index];
      final originalIndex = tickets.indexOf(ticket);

      tickets[originalIndex]['status'] = status;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ticket status updated to $status'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void showTicketDetails(Map<String, dynamic> ticket) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(ticket['id']),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customer: ${ticket['name']}'),
                const SizedBox(height: 8),
                Text('Email: ${ticket['email']}'),
                const SizedBox(height: 8),
                Text('Subject: ${ticket['subject']}'),
                const SizedBox(height: 8),
                Text('Date: ${ticket['date']}'),
                const SizedBox(height: 15),
                const Text(
                  'Customer Message:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(ticket['message']),
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Text('Status: '),
                    Text(
                      ticket['status'],
                      style: TextStyle(
                        color: getStatusColor(ticket['status']),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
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
    final pending = tickets
        .where((t) => t['status'] == 'Pending')
        .length;

    final inProgress = tickets
        .where((t) => t['status'] == 'In Progress')
        .length;

    final resolved = tickets
        .where((t) => t['status'] == 'Resolved')
        .length;

    final displayedTickets = filteredTickets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tickets Management'),
        backgroundColor: const Color(0xFF6750A4),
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
                Colors.purple,
              ),
              _statCard(
                'Pending',
                pending.toString(),
                Colors.orange,
              ),
              _statCard(
                'In Progress',
                inProgress.toString(),
                Colors.blue,
              ),
              _statCard(
                'Resolved',
                resolved.toString(),
                Colors.green,
              ),
            ],
          ),

          const SizedBox(height: 25),

          const Text(
            'All Support Tickets',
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
              hintText: 'Search by customer, ID or subject',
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
              labelText: 'Filter Tickets',
              prefixIcon: Icon(Icons.filter_list),
            ),
            items: const [
              DropdownMenuItem(
                value: 'All',
                child: Text('All Tickets'),
              ),
              DropdownMenuItem(
                value: 'Pending',
                child: Text('Pending'),
              ),
              DropdownMenuItem(
                value: 'In Progress',
                child: Text('In Progress'),
              ),
              DropdownMenuItem(
                value: 'Resolved',
                child: Text('Resolved'),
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

          if (displayedTickets.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text('No tickets found.'),
              ),
            ),

          ...displayedTickets.asMap().entries.map((entry) {
            final index = entry.key;
            final ticket = entry.value;
            final status = ticket['status'] as String;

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
                                ticket['name'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                ticket['id'],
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
                              color: getStatusColor(status),
                              fontSize: 11,
                            ),
                          ),
                          backgroundColor: getStatusColor(status)
                              .withValues(alpha: 0.12),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Text(
                      ticket['subject'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      ticket['date'],
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),

                    const Divider(height: 24),

                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            showTicketDetails(ticket);
                          },
                          icon: const Icon(Icons.visibility),
                          label: const Text('View Details'),
                        ),

                        const Spacer(),

                        PopupMenuButton<String>(
                          tooltip: 'Update Status',
                          onSelected: (value) {
                            updateStatus(index, value);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'Pending',
                              child: Text('Pending'),
                            ),
                            PopupMenuItem(
                              value: 'In Progress',
                              child: Text('In Progress'),
                            ),
                            PopupMenuItem(
                              value: 'Resolved',
                              child: Text('Resolved'),
                            ),
                          ],
                          child: const Row(
                            children: [
                              Text(
                                'Update',
                                style: TextStyle(
                                  color: Color(0xFF6750A4),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down,
                                color: Color(0xFF6750A4),
                              ),
                            ],
                          ),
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
