import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  File? _avatar;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSavedAvatar());
  }

  Future<void> _loadSavedAvatar() async {
    final file = await _avatarFile();
    if (await file.exists() && mounted) {
      setState(() => _avatar = file);
    }
  }

  Future<File> _avatarFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/avatar.jpg');
  }

  Future<void> _savePicked(XFile? picked) async {
    if (picked == null) return;
    final dest = await _avatarFile();
    await File(picked.path).copy(dest.path);
    if (!mounted) return;
    setState(() => _avatar = dest);
  }

  Future<void> _chooseFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    await _savePicked(picked);
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        final picked = await _picker.pickImage(source: ImageSource.camera);
        await _savePicked(picked);
      case PermissionStatus.denied:
      case PermissionStatus.restricted:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera permission is required to take a photo.'),
          ),
        );
      case PermissionStatus.permanentlyDenied:
        await _showSettingsDialog();
    }
  }

  Future<void> _showSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Camera permission disabled'),
        content: const Text(
          'Enable camera access in system settings to take a profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) {
      await openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 52,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.12,
                ),
                backgroundImage: _avatar == null ? null : FileImage(_avatar!),
                child: _avatar == null
                    ? Icon(
                        Icons.person_outline,
                        size: 48,
                        color: theme.colorScheme.primary,
                      )
                    : null,
              ),
              const SizedBox(height: 16),
              Text('Traveler Profile', style: theme.textTheme.titleMedium),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => unawaited(_chooseFromGallery()),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose photo'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => unawaited(_takePhoto()),
                icon: const Icon(Icons.camera_alt_outlined),
                label: const Text('Take photo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
