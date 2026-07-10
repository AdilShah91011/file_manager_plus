import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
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
    statusBarIconBrightness: Brightness.light,
    // Fixed parameter names below:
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
      initialRoute: '/',
      routes: {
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
