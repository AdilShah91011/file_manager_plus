import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/remote_location.dart';
import '../../../data/services/remote_network_service.dart';

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({super.key});

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  final List<RemoteLocation> _locations = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Remote Locations'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddRemote(context),
          ),
        ],
      ),
      body: _locations.isEmpty
          ? Column(
        children: [
          ListTile(
            leading: const Icon(Icons.add, color: AppColors.textPrimary),
            title: const Text('Add a remote location',
                style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
            onTap: () => _showAddRemote(context),
          ),
          const Divider(height: 1),
        ],
      )
          : ListView.separated(
        itemCount: _locations.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (_, i) {
          final loc = _locations[i];
          return ListTile(
            leading: const Icon(Icons.lan,
                color: AppColors.folderAmber, size: 36),
            title: Text(loc.displayName),
            subtitle: Text('${loc.username ?? 'anonymous'}@${loc.host}:${loc.port ?? ""}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () {
                setState(() => _locations.removeAt(i));
              },
            ),
          );
        },
      ),
    );
  }

  void _showAddRemote(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _AddRemoteSheet(
        parentContext: context,
        onAdd: (loc) => setState(() => _locations.add(loc)),
      ),
    );
  }
}

class _AddRemoteSheet extends StatelessWidget {
  final Function(RemoteLocation) onAdd;
  final BuildContext parentContext;

  const _AddRemoteSheet({
    super.key,
    required this.onAdd,
    required this.parentContext,
  });

  static const _options = [
    (RemoteType.localNetwork, 'Local Network', Icons.wifi),
    (RemoteType.smb, 'SMB Server', Icons.computer),
    (RemoteType.ftp, 'FTP Server', Icons.lan),
    (RemoteType.sftp, 'SFTP Server', Icons.lock),
    (RemoteType.webdav, 'WebDAV Storage', Icons.cloud_sync),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Add Remote',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          ..._options.map((o) {
            final (type, name, icon) = o;
            return ListTile(
              leading: Icon(icon, color: AppColors.folderAmber, size: 28),
              title: Text(name, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
              contentPadding: EdgeInsets.zero,
              onTap: () {
                Navigator.pop(context);
                _showConnectionForm(parentContext, type, name);
              },
            );
          }),
        ],
      ),
    );
  }

  void _showConnectionForm(BuildContext context, RemoteType type, String name) {
    final hostCtrl = TextEditingController();
    final userCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final portCtrl = TextEditingController();

    // Auto default ports layout mapping helpers
    if (type == RemoteType.ftp) portCtrl.text = "21";
    if (type == RemoteType.sftp) portCtrl.text = "22";
    if (type == RemoteType.smb) portCtrl.text = "445";

    // 🌟 FIX: isLoading yahan StatefulBuilder ke BAHAR declare kiya gaya hai.
    // Pehle ye StatefulBuilder ke builder function ke andar tha, jiski wajah se
    // har setDialogState() call ke baad jab builder dobara chalta tha,
    // `bool isLoading = false;` line phir se execute hokar value reset kar
    // deti thi — isliye loading spinner kabhi properly dikhta hi nahi tha.
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false, // User screen click lock during authentication verification
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Connect to $name'),
              content: isLoading
                  ? const SizedBox(
                height: 150,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text("Verifying Credentials...", style: TextStyle(fontSize: 13))
                    ],
                  ),
                ),
              )
                  : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: hostCtrl,
                      decoration: const InputDecoration(labelText: 'Host / IP Address (e.g. 192.168.1.5)'),
                      keyboardType: TextInputType.url,
                    ),
                    TextField(
                      controller: portCtrl,
                      decoration: const InputDecoration(labelText: 'Port'),
                      keyboardType: TextInputType.number,
                    ),
                    TextField(
                      controller: userCtrl,
                      decoration: const InputDecoration(labelText: 'Username (Optional)'),
                    ),
                    TextField(
                      controller: passCtrl,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                    ),
                  ],
                ),
              ),
              actions: isLoading
                  ? []
                  : [
                TextButton(
                    onPressed: () => Navigator.pop(dialogCtx),
                    child: const Text('CANCEL')),
                TextButton(
                  onPressed: () async {
                    if (hostCtrl.text.trim().isEmpty) return;

                    setDialogState(() => isLoading = true);

                    // 🌟 FIX: Kai baar user "192.168.1.16:2224" jaisa
                    // combined host:port ek hi Host field mein type kar
                    // deta hai (Port field khaali chhod ke). Agar aisa
                    // parse na kiya jaye, toh code apni taraf se ek
                    // alag port jod deta tha — jisse malformed URL
                    // banta tha (e.g. "192.168.1.16:2224:80") aur
                    // connection hamesha fail hota tha.
                    String host = hostCtrl.text.trim();
                    int port = int.tryParse(portCtrl.text.trim()) ?? 0;

                    if (host.contains(':')) {
                      final parts = host.split(':');
                      if (parts.length == 2) {
                        final embeddedPort = int.tryParse(parts[1].trim());
                        if (embeddedPort != null) {
                          host = parts[0].trim();
                          port = embeddedPort; // Host field ka port explicit hai, isko priority do
                        }
                      }
                    }

                    // 🌟 Real-time engine live check trigger
                    bool isConnected = false;
                    try {
                      isConnected = await RemoteNetworkService.testConnection(
                        type: type,
                        host: host,
                        port: port,
                        username: userCtrl.text.trim(),
                        password: passCtrl.text.trim(),
                      );
                    } catch (_) {
                      isConnected = false;
                    }

                    // Dialog ke context ka istemal karne se pehle check
                    // karo ke dialog abhi bhi mounted hai — agar user ne
                    // isi beech dialog band kar diya to setState/pop
                    // crash na kare.
                    if (!dialogCtx.mounted) return;

                    setDialogState(() => isLoading = false);

                    if (isConnected) {
                      onAdd(RemoteLocation(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        type: type,
                        host: host,
                        username: userCtrl.text.trim().isEmpty ? 'anonymous' : userCtrl.text.trim(),
                        port: port == 0 ? null : port,
                      ));
                      Navigator.pop(dialogCtx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Successfully Connected to $name!'), backgroundColor: Colors.green),
                        );
                      }
                    } else {
                      // Connection refused alerts inside standard Scaffold tree
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Connection Failed. Please check Host details or network!'), backgroundColor: Colors.redAccent),
                        );
                      }
                    }
                  },
                  child: const Text('CONNECT'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      // 🌟 Dialog band hote hi controllers dispose karo — pehle ye kabhi
      // dispose nahi hote the, jo memory leak tha.
      hostCtrl.dispose();
      userCtrl.dispose();
      passCtrl.dispose();
      portCtrl.dispose();
    });
  }
}