import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 🌟 MethodChannel ke liye import
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/remote_location.dart';

final _cloudLocationsProvider = StateProvider<List<CloudLocation>>((ref) => []);

class CloudScreen extends ConsumerWidget {
  const CloudScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locations = ref.watch(_cloudLocationsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Cloud'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddCloud(context, ref),
          ),
        ],
      ),
      body: locations.isEmpty
          ? Column(
        children: [
          ListTile(
            leading: const Icon(Icons.add, color: AppColors.textPrimary),
            title: const Text('Add a cloud location',
                style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
            onTap: () => _showAddCloud(context, ref),
          ),
          const Divider(height: 1),
        ],
      )
          : ListView.separated(
        itemCount: locations.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final loc = locations[i];
          return ListTile(
            leading: _cloudIcon(loc.type),
            title: Text(loc.displayName),
            subtitle: Text(loc.accountEmail,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
              onPressed: () {},
            ),
          );
        },
      ),
    );
  }

  Widget _cloudIcon(CloudType type) {
    switch (type) {
      case CloudType.googleDrive:
        return const _ColorIcon(icon: Icons.add_to_drive, color: Colors.blue);
      case CloudType.dropbox:
        return const _ColorIcon(icon: Icons.cloud, color: Color(0xFF0061FF));
      case CloudType.oneDrive:
        return const _ColorIcon(icon: Icons.cloud, color: Color(0xFF0078D4));
      case CloudType.box:
        return const _ColorIcon(icon: Icons.cloud, color: Color(0xFF0061D5));
      case CloudType.nextcloud:
        return const _ColorIcon(icon: Icons.cloud_circle, color: Color(0xFF0082C9));
      case CloudType.pCloud:
        return const _ColorIcon(icon: Icons.cloud, color: Color(0xFF20B2AA));
      case CloudType.yandex:
        return const _ColorIcon(icon: Icons.cloud, color: Color(0xFFFC3F1D));
    }
  }

  static void _showAddCloud(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _AddCloudSheet(ref: ref),
    );
  }
}

class _AddCloudSheet extends StatelessWidget {
  final WidgetRef ref;
  _AddCloudSheet({required this.ref});

  // 🌟 Method channel definition
  static const _channel = MethodChannel('com.file_manager_plus/accounts');

  static const _services = [
    (CloudType.dropbox, 'Dropbox', Color(0xFF0061FF), Icons.cloud),
    (CloudType.googleDrive, 'Google Drive', Color(0xFF4285F4), Icons.add_to_drive),
    (CloudType.oneDrive, 'OneDrive', Color(0xFF0078D4), Icons.cloud),
    (CloudType.box, 'Box', Color(0xFF0061D5), Icons.cloud_queue),
    (CloudType.nextcloud, 'Nextcloud', Color(0xFF0082C9), Icons.cloud_circle),
    (CloudType.pCloud, 'pCloud', Color(0xFF20B2AA), Icons.cloud_done),
    (CloudType.yandex, 'Yandex', Color(0xFFFC3F1D), Icons.cloud_upload),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add Cloud',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          ..._services.map((s) {
            final (type, name, color, icon) = s;
            return ListTile(
              leading: Icon(icon, color: color, size: 28),
              title: Text(name, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
              contentPadding: EdgeInsets.zero,
              onTap: () {
                Navigator.pop(context);
                _fetchAndShowDeviceAccounts(context, type, name);
              },
            );
          }),
        ],
      ),
    );
  }


  Future<void> _fetchAndShowDeviceAccounts(BuildContext context, CloudType type, String name) async {
    List<String> dynamicEmails = [];

    try {
      // 1. 🌟 Runtime par user se permission check aur request karein
      PermissionStatus status = await Permission.contacts.status;
      if (status.isDenied || status.isPermanentlyDenied) {
        status = await Permission.contacts.request();
      }

      // 2. Agar permission mil gayi, toh native method invoke karein
      if (status.isGranted) {
        final List<dynamic>? result = await _channel.invokeMethod('getDeviceEmails');
        if (result != null) {
          dynamicEmails = result.cast<String>();
        }
      } else {
        debugPrint("GET_ACCOUNTS / Contacts permission status: Denied");
      }
    } catch (e) {
      debugPrint("Native Channel Error: $e");
    }

    // Fallback static arrays check (Sirf tab chalega agar wakai koi account register na ho ya permission na mile)
    if (dynamicEmails.isEmpty) {
      dynamicEmails = [
        'adnanqasim804@gmail.com',
        'adnanqasim326@gmail.com',
        'flutter.dev804@gmail.com',
      ];
    }

      if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (_) => _AccountPickerDialog(
        type: type,
        serviceName: name,
        emailsList: dynamicEmails,
        onAccountSelected: (email) {
          ref.read(_cloudLocationsProvider.notifier).state = [
            ...ref.read(_cloudLocationsProvider),
            CloudLocation(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              type: type,
              accountEmail: email,
            ),
          ];
        },
      ),
    );
  }}

class _AccountPickerDialog extends StatefulWidget {
  final CloudType type;
  final String serviceName;
  final List<String> emailsList;
  final Function(String) onAccountSelected;

  const _AccountPickerDialog({
    required this.type,
    required this.serviceName,
    required this.emailsList,
    required this.onAccountSelected,
  });

  @override
  State<_AccountPickerDialog> createState() => _AccountPickerDialogState();
}

class _AccountPickerDialogState extends State<_AccountPickerDialog> {
  String? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.emailsList.isNotEmpty) {
      _selected = widget.emailsList.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Choose account for ${widget.serviceName}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: widget.emailsList.length,
          itemBuilder: (_, i) => RadioListTile<String>(
            value: widget.emailsList[i],
            groupValue: _selected,
            activeColor: AppColors.accent,
            onChanged: (v) => setState(() => _selected = v),
            title: Text(widget.emailsList[i], style: const TextStyle(fontSize: 14)),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        TextButton(
          onPressed: _selected == null
              ? null
              : () {
            widget.onAccountSelected(_selected!);
            Navigator.pop(context);
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _ColorIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _ColorIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Icon(icon, color: color, size: 28);
}