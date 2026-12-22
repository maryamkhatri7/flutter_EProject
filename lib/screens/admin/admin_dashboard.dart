
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'inventory_screen.dart';
import 'support_screen.dart';
import 'tickets_screen.dart';
import 'feedback_screen.dart';
import 'analytics_screen.dart';
import 'reports_screen.dart';
import 'activity_screen.dart';
import 'admin_settings.dart';
import 'categories_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  static const Color primary = Color(0xFF6750A4);

  void openScreen(BuildContext context, Widget screen) {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => screen,
      ),
    );
  }

  static Widget _menuItem(
    BuildContext context,
    IconData icon,
    String title,
  ) {

    return ListTile(
      leading: Icon(icon, color: primary),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);

        if (title == 'Dashboard') {
          return;
        } else if (title == 'Inventory') {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => const InventoryScreen(),
          ));
        } else if (title == 'Categories') {
          Navigator.push(context, MaterialPageRoute(
            builder: (context) => const CategoriesScreen(),
          ));
        } else if (title == 'Customer Support') {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => const SupportScreen(),
          ));
        } else if (title == 'Tickets') {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => const TicketsScreen(),
          ));
        } else if (title == 'Feedback') {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => const FeedbackScreen(),
          ));
        } else if (title == 'Analytics') {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => const AnalyticsScreen(),
          ));
        } else if (title == 'Reports') {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => const ReportsScreen(),
          ));
        } else if (title == 'Activity') {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => const ActivityScreen(),
          ));
        } else if (title == 'Admin Settings') {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => const AdminSettings(),
          ));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BabyShopHub Admin'),
        actions: [
  IconButton(
    tooltip: 'Logout',
    icon: const Icon(Icons.logout),
    onPressed: () async {
      await AuthService().signOut();
    },
  ),
  const Padding(
    padding: EdgeInsets.only(right: 16),
    child: Icon(Icons.notifications_none),
  ),
],
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.admin_panel_settings,
                      size: 32,
                      color: primary,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'BabyShopHub',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Administrator Panel',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            _menuItem(context, Icons.dashboard, 'Dashboard'),
            _menuItem(context, Icons.inventory_2, 'Inventory'),
            _menuItem(context, Icons.category, 'Categories'),
            _menuItem(context, Icons.support_agent, 'Customer Support'),
            _menuItem(context, Icons.confirmation_number, 'Tickets'),
            _menuItem(context, Icons.reviews, 'Feedback'),

            const Divider(),

            _menuItem(context, Icons.analytics, 'Analytics'),
            _menuItem(context, Icons.assessment, 'Reports'),
            _menuItem(context, Icons.history, 'Activity'),
            _menuItem(context, Icons.settings, 'Admin Settings'),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome, Admin!',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Here is your BabyShopHub business overview.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            const Text(
              'Dashboard Overview',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final count = width > 1000
                    ? 4
                    : width > 550
                        ? 2
                        : 1;

                return GridView.count(
                  crossAxisCount: count,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: count == 1 ? 3.0 : 1.6,
                  children: [
                    _statCard(
                      'Total Sales',
                      'Rs. 245,000',
                      Icons.currency_rupee,
                      Colors.green,
                    ),
                    _statCard(
                      'Total Orders',
                      '125',
                      Icons.shopping_bag,
                      Colors.blue,
                    ),
                    _statCard(
                      'Customers',
                      '86',
                      Icons.people,
                      Colors.orange,
                    ),
                    _statCard(
                      'Products',
                      '48',
                      Icons.inventory_2,
                      Colors.purple,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 28),

            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _quickAction(
                  context,
                  'Inventory',
                  Icons.add_box,
                  const InventoryScreen(),
                ),
                _quickAction(
                  context,
                  'Support Tickets',
                  Icons.confirmation_number,
                  const TicketsScreen(),
                ),
                _quickAction(
                  context,
                  'Feedback',
                  Icons.reviews,
                  const FeedbackScreen(),
                ),
                _quickAction(
                  context,
                  'Analytics',
                  Icons.analytics,
                  const AnalyticsScreen(),
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'Recent Orders',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _orderCard(
              'ORD-001',
              'Ali Ahmed',
              'Rs. 12,500',
              'Completed',
              Colors.green,
            ),

            _orderCard(
              'ORD-002',
              'Sara Khan',
              'Rs. 8,000',
              'Pending',
              Colors.orange,
            ),

            _orderCard(
              'ORD-003',
              'Ahmed Raza',
              'Rs. 15,500',
              'Processing',
              Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 17,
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

  Widget _quickAction(
    BuildContext context,
    String title,
    IconData icon,
    Widget screen,
  ) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => screen),
        );
      },
      icon: Icon(icon),
      label: Text(title),
    );
  }

  Widget _orderCard(
    String orderId,
    String customer,
    String amount,
    String status,
    Color color,
  ) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFEDE7F6),
          child: Icon(Icons.shopping_bag, color: primary),
        ),
        title: Text(
          orderId,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$customer • $amount'),
        trailing: Text(
          status,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
