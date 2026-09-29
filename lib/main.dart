import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
// Note: Baki imports aapke existing code wale hi rahenge...
import 'presentation/screens/permission/permission_gate_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/browser/browser_screen.dart';
import 'presentation/screens/images/images_screen.dart';
import 'presentation/screens/audio/audio_screen.dart';
import 'presentation/screens/videos/videos_screen.dart';
import 'presentation/screens/documents/documents_screen.dart';
import 'presentation/screens/new_files/new_files_screen.dart';
import 'presentation/screens/storage_analysis/storage_analysis_screen.dart';
import 'presentation/screens/cloud/cloud_screen.dart';
import 'presentation/screens/remote/remote_screen.dart';
import 'presentation/screens/access_network/access_network_screen.dart';
import 'presentation/screens/settings/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark, // Changed to dark for light background
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(const ProviderScope(child: FileManagerApp()));
}

class FileManagerApp extends StatelessWidget {
  const FileManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'File Manager +',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/splash', // Initial route splash screen rakha hai
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/': (context) => const PermissionGateScreen(),
        '/home': (context) => const HomeScreen(),
        '/browser': (context) => const BrowserScreen(
          path: '/storage/emulated/0',
          title: 'Main storage',
        ),
        '/images': (context) => const ImagesScreen(),
        '/audio': (context) => const AudioScreen(),
        '/videos': (context) => const VideosScreen(),
        '/documents': (context) => const DocumentsScreen(),
        '/new-files': (context) => const NewFilesScreen(),
        '/storage-analysis': (context) => const StorageAnalysisScreen(),
        '/cloud': (context) => const CloudScreen(),
        '/remote': (context) => const RemoteScreen(),
        '/access-network': (context) => const AccessNetworkScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}

// Attractive Splash Screen Widget
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();

    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacementNamed(context, '/');
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _animation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.folder_copy_rounded, size: 100, color: Colors.blueAccent),
              const SizedBox(height: 20),
              const Text(
                'File Manager +',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 10),
              const CircularProgressIndicator(color: Colors.blueAccent),
            ],
          ),
        ),
      ),
    );
  }
}