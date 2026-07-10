import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:ftp_server/file_operations/virtual_file_operations.dart';
import 'package:ftp_server/ftp_server.dart';
import 'package:ftp_server/server_type.dart';
import 'package:network_info_plus/network_info_plus.dart';
import '../../../core/theme/app_colors.dart';

class AccessNetworkScreen extends StatefulWidget {
  const AccessNetworkScreen({super.key});

  @override
  State<AccessNetworkScreen> createState() => _AccessNetworkScreenState();
}

class _AccessNetworkScreenState extends State<AccessNetworkScreen> {
  bool _randomPassword = true;
  bool _showHidden = false;
  bool _serviceRunning = false;
  bool _isStarting = false; // Loader state jab port dhoonda ja raha ho

  String? _serviceUrl;
  String? _serviceUser;
  String? _servicePass;

  // 🌟 Actual Active FTP Server Instance Holder
  FtpServer? _ftpServer;
  final NetworkInfo _networkInfo = NetworkInfo();

  @override
  void dispose() {
    // Agar screen close ho toh server safe close ho jaye back-end par.
    // IMPORTANT: dispose() ke andar setState kabhi mat karo — widget already
    // destroy ho raha hota hai, isliye seedha engine hi stop karo, UI update nahi.
    _ftpServer?.stop();
    _ftpServer = null;
    super.dispose();
  }

  // 🔍 Port availability check karke pehla free port dhoondo
  // Ye SocketException "shared flag" wali error se bachata hai jo tab aati hai
  // jab purana socket OS level par abhi bhi bind hai
  Future<int> _findAvailablePort(int preferredPort, {int attempts = 20}) async {
    for (int i = 0; i < attempts; i++) {
      final int port = preferredPort + i;
      try {
        final testSocket = await ServerSocket.bind(InternetAddress.anyIPv4, port);
        await testSocket.close();
        return port; // Ye port free mila
      } catch (_) {
        continue; // Busy hai, agla try karo
      }
    }
    // Sab busy the — original port hi return karo, aage jaake proper error dikh jayega
    return preferredPort;
  }

  // 🚀 Server Start Logic
  Future<void> _startService() async {
    if (!mounted) return;
    setState(() => _isStarting = true); // Loader state feedback

    try {
      // 1. Live Device Wi-Fi IP fetch karein
      // ⏱️ Timeout lagaya kyunki agar Location permission missing ho (Android
      // 10+ par WiFi IP fetch ke liye zaroori hai), ye call kabhi resolve
      // nahi hota aur loader hamesha ke liye atka reh jaata hai.
      String? localIp;
      try {
        localIp = await _networkInfo
            .getWifiIP()
            .timeout(const Duration(seconds: 4));
      } catch (_) {
        localIp = null; // Timeout ya permission error — fallback pe chalo
      }
      if (localIp == null || localIp.isEmpty) {
        // Fallback local addresses if off-grid
        localIp = "127.0.0.1";
      }

      // Har await ke baad screen abhi bhi zinda hai ya nahi, check karo —
      // agar user isi beech back chala gaya, aage ka kaam rok do, setState mat karo.
      if (!mounted) return;

      // 2. Pehle free port dhoondo (stale/busy socket se bachne ke liye)
      final int customPort = await _findAvailablePort(2221)
          .timeout(const Duration(seconds: 6), onTimeout: () => 2221);

      if (!mounted) return;

      final String user = 'admin';
      // User specific password configuration matching logic
      final String pass = _randomPassword
          ? (1000 + Random().nextInt(9000)).toString()
          : '12345';

      // 3. Initialize FTP Server Engine targeting mobile core shared storage
      final ftpServer = FtpServer(
        customPort,
        username: user,
        password: pass,
        fileOperations: VirtualFileOperations(['/storage/emulated/0']),
        serverType: ServerType.readAndWrite,
      );

      // 4. Fire up the native dynamic background socket listener
      // ⚠️ IMPORTANT: start() ka Future tab tak resolve nahi hota jab tak
      // server chal raha ho (ye poora accept-loop return karta hai). Isliye
      // startInBackground() use karo — ye turant return karta hai aur server
      // background mein chalta rehta hai.
      await ftpServer.startInBackground();

      if (!mounted) {
        // Screen ja chuki hai jab tak server start hua — turant band kar do,
        // koi zombie server background mein na chalta rahe.
        ftpServer.stop();
        return;
      }

      _ftpServer = ftpServer;
      setState(() {
        _serviceRunning = true;
        _isStarting = false;
        _serviceUrl = 'ftp://$localIp:$customPort';
        _serviceUser = user;
        _servicePass = pass;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('FTP Server started successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        _stopFtpEngine();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start server: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      } else {
        // Screen gayab hai — sirf engine cleanup karo, UI touch mat karo
        _ftpServer?.stop();
        _ftpServer = null;
      }
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  // 🛑 Server Stop Action Handling
  void _stopService() {
    _stopFtpEngine();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Service stopped'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _stopFtpEngine() {
    if (_ftpServer != null) {
      _ftpServer!.stop();
      _ftpServer = null;
    }
    setState(() {
      _serviceRunning = false;
      _serviceUrl = null;
      _serviceUser = null;
      _servicePass = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Access from network'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                    color: _serviceRunning ? Colors.green : AppColors.accent,
                    width: 1.5
                ),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: _randomPassword,
                        onChanged: _serviceRunning ? null : (v) =>
                            setState(() => _randomPassword = v ?? true),
                      ),
                      const Text('Random 4-Digit Password',
                          style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                        value: _showHidden,
                        onChanged: _serviceRunning ? null : (v) =>
                            setState(() => _showHidden = v ?? false),
                      ),
                      const Text('Show hidden files',
                          style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
                    ],
                  ),
                  const Divider(height: 24),

                  if (_serviceRunning && _serviceUrl != null) ...[
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_tethering, color: Colors.green, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'FTP Server is LIVE',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.green),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _InfoRow(label: 'FTP URL:', value: _serviceUrl!),
                    _InfoRow(label: 'ID / User:', value: _serviceUser!),
                    _InfoRow(label: 'Password:', value: _servicePass!),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          minimumSize: const Size(double.infinity, 46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))
                      ),
                      onPressed: _stopService,
                      child: const Text('STOP FTP ENGINE', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ] else ...[
                    const Text(
                      'Start the service to generate a live network socket link and pipe data to connected remote computers.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          minimumSize: const Size(double.infinity, 46),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))
                      ),
                      onPressed: _isStarting ? null : _startService,
                      child: _isStarting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text('START FTP ENGINE', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 85,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4)
              ),
              child: SelectableText(
                value,
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}