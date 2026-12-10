import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'settings_model.dart';
import '../auth/auth_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings & profile')),
      body: ListView(
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: const Text('Profile photo'),
            subtitle: Text(settings.photoPath == null
                ? 'Choose a photo from your device'
                : 'Photo selected'),
            onTap: () => _pickPhoto(context),
          ),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: settings.setDarkMode,
          ),
          ListTile(
            title: const Text('Default trip filter'),
            trailing: DropdownButton<String>(
              value: settings.defaultFilter,
              items: const ['All', 'Planned', 'Visited', 'Cancelled']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (v) {
                if (v != null) settings.setDefaultFilter(v);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => context.read<AuthModel>().signOut(),
          ),
        ],
      ),
    );
  }

  Future<void> _pickPhoto(BuildContext context) async {
    if (!kIsWeb) {
      final permission = await Permission.photos.request();
      if (permission.isPermanentlyDenied && context.mounted) {
        final openSettings = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Permission required'),
            content: const Text('Allow photo access in system settings.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel')),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Open settings')),
            ],
          ),
        );
        if (openSettings == true) await openAppSettings();
        return;
      }
      if (!permission.isGranted) return;
    }
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null && context.mounted) {
      await context.read<SettingsModel>().setPhotoPath(image.path);
    }
  }
}
