
import 'package:flutter/material.dart';

class AdminSettings extends StatefulWidget {
  const AdminSettings({super.key});

  @override
  State<AdminSettings> createState() => _AdminSettingsState();
}

class _AdminSettingsState extends State<AdminSettings> {
  static const Color primary = Color(0xFF6750A4);

  String adminName = 'Admin User';
  String adminEmail = 'admin@babyshophub.com';
  String selectedLanguage = 'English';

  bool emailNotifications = true;
  bool orderNotifications = true;
  bool supportNotifications = true;
  bool feedbackNotifications = true;

  void editProfile() {
    final nameController = TextEditingController(text: adminName);
    final emailController = TextEditingController(text: adminEmail);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Admin Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Admin Name',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Admin Email',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = nameController.text.trim();
                final email = emailController.text.trim();

                if (name.isEmpty ||
                    !email.contains('@') ||
                    !email.contains('.')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter valid profile details.'),
                    ),
                  );
                  return;
                }

                setState(() {
                  adminName = name;
                  adminEmail = email;
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile updated for this session.'),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ).then((_) {
      nameController.dispose();
      emailController.dispose();
    });
  }

  void saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved for this session.'),
      ),
    );
  }

  void showSecurityInfo() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Account Security'),
          content: const Text(
            'Your admin account security settings will be '
            'connected with Firebase Authentication during '
            'the integration stage.',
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
        title: const Text('Admin Settings'),
        backgroundColor: primary,
        foregroundColor: Colors.white,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Settings & Preferences',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          // Admin Profile
          const Text(
            'Admin Profile',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 38,
                    backgroundColor: Color(0xFFEDE7F6),
                    child: Icon(
                      Icons.admin_panel_settings,
                      size: 42,
                      color: primary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    adminName,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    adminEmail,
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 6),

                  const Chip(
                    label: Text('Administrator'),
                    backgroundColor: Color(0xFFEDE7F6),
                    labelStyle: TextStyle(color: primary),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: editProfile,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profile'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          // Notifications
          const Text(
            'Notification Preferences',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.email_outlined),
                  title: const Text('Email Notifications'),
                  subtitle: const Text('Receive email alerts'),
                  value: emailNotifications,
                  onChanged: (value) {
                    setState(() {
                      emailNotifications = value;
                    });
                  },
                ),

                const Divider(height: 1),

                SwitchListTile(
                  secondary: const Icon(Icons.shopping_bag_outlined),
                  title: const Text('Order Notifications'),
                  subtitle: const Text('Receive new order alerts'),
                  value: orderNotifications,
                  onChanged: (value) {
                    setState(() {
                      orderNotifications = value;
                    });
                  },
                ),

                const Divider(height: 1),

                SwitchListTile(
                  secondary: const Icon(Icons.support_agent),
                  title: const Text('Support Notifications'),
                  subtitle: const Text('Receive customer query alerts'),
                  value: supportNotifications,
                  onChanged: (value) {
                    setState(() {
                      supportNotifications = value;
                    });
                  },
                ),

                const Divider(height: 1),

                SwitchListTile(
                  secondary: const Icon(Icons.rate_review),
                  title: const Text('Feedback Notifications'),
                  subtitle: const Text('Receive new feedback alerts'),
                  value: feedbackNotifications,
                  onChanged: (value) {
                    setState(() {
                      feedbackNotifications = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // App Preferences
          const Text(
            'App Preferences',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.language, color: primary),
                      SizedBox(width: 10),
                      Text(
                        'Language',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: selectedLanguage,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'English',
                        child: Text('English'),
                      ),
                      DropdownMenuItem(
                        value: 'Urdu',
                        child: Text('Urdu'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          selectedLanguage = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          // Security
          const Text(
            'Security & Privacy',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFEDE7F6),
                child: Icon(
                  Icons.security,
                  color: primary,
                ),
              ),
              title: const Text('Account Security'),
              subtitle: const Text(
                'View account security information',
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: showSecurityInfo,
            ),
          ),

          const SizedBox(height: 25),

          // About
          const Text(
            'About Application',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(0xFFEDE7F6),
                child: Icon(
                  Icons.child_care,
                  color: primary,
                ),
              ),
              title: Text('BabyShopHub'),
              subtitle: Text('Admin Panel • Version 1.0.0'),
            ),
          ),

          const SizedBox(height: 25),

          // Save
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saveSettings,
              icon: const Icon(Icons.save),
              label: const Text('Save Settings'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
