import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/device_repository.dart';
import '../../auth/data/auth_repository.dart';

final notificationsEnabledProvider = StateProvider<bool>((ref) => true);
final languageProvider = StateProvider<String>((ref) => 'English');

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNotificationsEnabled = ref.watch(notificationsEnabledProvider);
    final currentLanguage = ref.watch(languageProvider);
    final user = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile & Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // User Avatar / Contact Section
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user?.displayName ?? 'Farm Manager',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  user?.email ?? 'manager@aquafarm.com',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ... rest of the children ...
          Text(
            'Preferences',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Notifications Toggle
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Theme.of(context).colorScheme.surface,
            margin: const EdgeInsets.only(bottom: 8),
            child: SwitchListTile(
              title: const Text(
                'Push Notifications',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Receive alerts for missed feedings'),
              secondary: const Icon(Icons.notifications_active),
              value: isNotificationsEnabled,
              onChanged: (val) =>
                  ref.read(notificationsEnabledProvider.notifier).state = val,
            ),
          ),

          // Change Language
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Theme.of(context).colorScheme.surface,
            margin: const EdgeInsets.only(bottom: 32),
            child: ListTile(
              leading: const Icon(Icons.language),
              title: const Text(
                'Language',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: DropdownButton<String>(
                value: currentLanguage,
                underline: const SizedBox(),
                items: <String>['English', 'Spanish', 'French'].map((
                  String value,
                ) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    ref.read(languageProvider.notifier).state = newValue;
                  }
                },
              ),
            ),
          ),

          Text(
            'Support',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          // Manage Devices
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Theme.of(context).colorScheme.surface,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.router_outlined),
              title: const Text(
                'Manage Devices',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${ref.watch(registeredDevicesProvider).length} connected',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showManageDevicesDialog(context, ref),
            ),
          ),

          // Help and Support
          // Contact Support
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: Theme.of(context).colorScheme.surface,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: const Icon(Icons.support_agent),
              title: const Text(
                'Contact Support',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // Open Email or Chat
              },
            ),
          ),
          const SizedBox(height: 32),
          // Sign Out Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => ref.read(authRepositoryProvider).signOut(),
              icon: const Icon(Icons.logout),
              label: const Text('Sign Out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showManageDevicesDialog(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(registeredDevicesProvider);
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage Devices'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...devices.map(
                (d) => ListTile(
                  title: Text(d),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      ref
                          .read(registeredDevicesProvider.notifier)
                          .removeDevice(d);
                    },
                  ),
                ),
              ),
              const Divider(),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Add New Device ID',
                  hintText: 'e.g. FEEDER-02',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref
                    .read(registeredDevicesProvider.notifier)
                    .addDevice(controller.text.trim());
                controller.clear();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
