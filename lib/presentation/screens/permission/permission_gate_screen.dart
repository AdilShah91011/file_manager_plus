import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/file_system_provider.dart';
import '../home/home_screen.dart';

/// The very first screen shown when the app launches. It makes sure we
/// actually have real file-system access granted before handing control to
/// the rest of the app — this is what was missing before, which is why the
/// app kept falling back to hardcoded "mock" data: the permission was
/// declared in the manifest but never actually requested at runtime.
class PermissionGateScreen extends ConsumerStatefulWidget {
  const PermissionGateScreen({super.key});

  @override
  ConsumerState<PermissionGateScreen> createState() => _PermissionGateScreenState();
}

class _PermissionGateScreenState extends ConsumerState<PermissionGateScreen>
    with WidgetsBindingObserver {
  bool _requesting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Ask immediately on first launch.
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestPermission());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When the user comes back from the system Settings screen (after
    // granting "All files access"), re-check without prompting again.
    if (state == AppLifecycleState.resumed) {
      ref.read(storagePermissionProvider.notifier).checkOnly();
    }
  }

  Future<void> _requestPermission() async {
    setState(() => _requesting = true);
    await ref.read(storagePermissionProvider.notifier).request();
    if (mounted) setState(() => _requesting = false);
  }

  @override
  Widget build(BuildContext context) {
    final permissionAsync = ref.watch(storagePermissionProvider);

    return permissionAsync.when(
      loading: () => const _LoadingView(),
      error: (_, __) => _PermissionRequestView(
        requesting: _requesting,
        onGrant: _requestPermission,
      ),
      data: (granted) {
        if (granted) return const HomeScreen();
        return _PermissionRequestView(
          requesting: _requesting,
          onGrant: _requestPermission,
        );
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
    );
  }
}

class _PermissionRequestView extends ConsumerWidget {
  final bool requesting;
  final VoidCallback onGrant;
  const _PermissionRequestView({required this.requesting, required this.onGrant});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96, height: 96,
                decoration: BoxDecoration(
                  color: AppColors.accentLight.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.folder_open, size: 48, color: AppColors.accent),
              ),
              const SizedBox(height: 24),
              const Text(
                'Storage access needed',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 10),
              const Text(
                'File Manager + needs permission to view, open and manage the '
                'files that are actually on your device — photos, videos, '
                'audio and documents. Nothing is uploaded anywhere.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: requesting ? null : onGrant,
                  child: requesting
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Grant access'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () async {
                  final notifier = ref.read(storagePermissionProvider.notifier);
                  final permanentlyDenied = await notifier.isPermanentlyDenied();
                  if (permanentlyDenied) {
                    await notifier.openSettings();
                  } else {
                    onGrant();
                  }
                },
                child: const Text('Open app settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
