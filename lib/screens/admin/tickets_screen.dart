
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/firestore_service.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final FirestoreService _service = FirestoreService();
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ADD NEW TICKET
  Future<void> addTicket() async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final subjectController = TextEditingController();
    final messageController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Support Ticket'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Customer Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Customer Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subjectController,
                  decoration: const InputDecoration(
                    labelText: 'Subject',
                    prefixIcon: Icon(Icons.subject),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: messageController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Customer Message',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.message),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final email = emailController.text.trim();
                final subject = subjectController.text.trim();
                final message = messageController.text.trim();

                if (name.isEmpty ||
                    !email.contains('@') ||
                    subject.isEmpty ||
                    message.isEmpty) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Please complete all fields correctly.'),
                    ),
                  );
                  return;
                }

                try {
                  await _service.addTicket(
                    name: name,
                    email: email,
                    subject: subject,
                    message: message,
                  );

                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ticket saved to Firebase.'),
                    ),
                  );
                } catch (error) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Could not save ticket: $error'),
                    ),
                  );
                }
              },
              child: const Text('Save Ticket'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    emailController.dispose();
    subjectController.dispose();
    messageController.dispose();
  }

  // UPDATE TICKET STATUS
  Future<void> updateStatus(
    String ticketId,
    String status,
  ) async {
    try {
      await _service.updateTicketStatus(
        ticketId: ticketId,
        status: status,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ticket status updated to $status.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update ticket: $error'),
        ),
      );
    }
  }

  // STATUS COLORS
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

  // FORMAT FIRESTORE DATE
  String formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }

    return 'Recently created';
  }

  // VIEW TICKET DETAILS
  void showTicketDetails(Map<String, dynamic> ticket) {
    final status = ticket['status']?.toString() ?? 'Pending';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Ticket Details'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ticket ID: ${ticket['id']}'),
                const SizedBox(height: 10),
                Text('Customer: ${ticket['name'] ?? 'Unknown'}'),
                const SizedBox(height: 8),
                Text('Email: ${ticket['email'] ?? 'Not provided'}'),
                const SizedBox(height: 8),
                Text('Subject: ${ticket['subject'] ?? 'No subject'}'),
                const SizedBox(height: 8),
                Text('Date: ${formatDate(ticket['createdAt'])}'),
                const SizedBox(height: 16),
                const Text(
                  'Customer Message',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Text(ticket['message'] ?? 'No message'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Status: '),
                    Text(
                      status,
                      style: TextStyle(
                        color: getStatusColor(status),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tickets Management'),
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTicket,
        backgroundColor: const Color(0xFF6750A4),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Ticket'),
      ),

      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.streamTickets(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load tickets:\n${snapshot.error}',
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
              .where((ticket) => ticket['status'] == 'Pending')
              .length;

          final inProgress = tickets
              .where((ticket) => ticket['status'] == 'In Progress')
              .length;

          final resolved = tickets
              .where((ticket) => ticket['status'] == 'Resolved')
              .length;

          final query = searchController.text.toLowerCase();

          final filteredTickets = tickets.where((ticket) {
            final name = (ticket['name'] ?? '').toString().toLowerCase();
            final subject =
                (ticket['subject'] ?? '').toString().toLowerCase();
            final id = (ticket['id'] ?? '').toString().toLowerCase();

            final matchesSearch = name.contains(query) ||
                subject.contains(query) ||
                id.contains(query);

            final matchesFilter = selectedFilter == 'All' ||
                ticket['status'] == selectedFilter;

            return matchesSearch && matchesFilter;
          }).toList();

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
                initialValue: selectedFilter,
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

              Text(
                'Tickets (${filteredTickets.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (filteredTickets.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text('No tickets found in Firebase.'),
                  ),
                ),

              ...filteredTickets.map((ticket) {
                final status =
                    ticket['status']?.toString() ?? 'Pending';

                final ticketId = ticket['id'].toString();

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
                                    ticket['name']?.toString() ?? 'Unknown',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    'ID: ${ticketId.substring(0, ticketId.length > 8 ? 8 : ticketId.length)}',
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
                              backgroundColor:
                                  getStatusColor(status).withValues(
                                alpha: 0.12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          ticket['subject']?.toString() ?? 'No subject',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          formatDate(ticket['createdAt']),
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),

                        const Divider(height: 24),

                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => showTicketDetails(ticket),
                              icon: const Icon(Icons.visibility),
                              label: const Text('Details'),
                            ),

                            const Spacer(),

                            PopupMenuButton<String>(
                              tooltip: 'Update Status',
                              onSelected: (value) {
                                updateStatus(ticketId, value);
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
                                    'Update Status',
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

              const SizedBox(height: 75),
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
