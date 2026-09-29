import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/favorites_provider.dart';
import '../../../data/providers/history_provider.dart';
import '../../../data/providers/file_system_provider.dart';
import '../../../data/providers/recycle_provider.dart';
import '../../screens/browser/browser_screen.dart';
import '../../screens/recycle/recycle_bin_screen.dart';

class AppDrawer extends ConsumerStatefulWidget {
  const AppDrawer({super.key});

  @override
  ConsumerState<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends ConsumerState<AppDrawer>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            TabBar(
              controller: _tabController,
              tabs: const [
                Tab(icon: Icon(Icons.folder)),
                Tab(icon: Icon(Icons.star)),
                Tab(icon: Icon(Icons.history)),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _FilesTab(),
                  _FavoritesTab(),
                  _HistoryTab(),
                ],
              ),
            ),
            const _PremiumBanner(),
          ],
        ),
      ),
    );
  }
}

class _FilesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storageAsync = ref.watch(storageInfoProvider);
    final recycledCount = ref.watch(recycleBinProvider).length;

    void handleAction(String action, String path, String name) {
      if (action == 'pin') {
        ref.read(favoritesProvider.notifier).add(path, name);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"$name" added to Favorites')));
      } else if (action == 'remove') {
        ref.read(favoritesProvider.notifier).remove(path);
        ref.read(recycleBinProvider.notifier).add(path, name);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('"$name" moved to Recycle Bin')));
      }
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _DrawerItem(
          icon: const Icon(Icons.home, color: Colors.red),
          title: 'Home',
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
          },
        ),
        storageAsync.when(
          data: (info) => _StorageItem(info: info),
          loading: () => const _DrawerItem(
              icon: Icon(Icons.storage, color: AppColors.textSecondary),
              title: 'Main storage'),
          error: (_, __) => const _DrawerItem(
              icon: Icon(Icons.storage, color: AppColors.textSecondary),
              title: 'Main storage'),
        ),
        _DrawerItem(
          icon: const Icon(Icons.delete, color: Colors.blueAccent),
          title: 'Recycle Bin',
          trailing: Text(
            recycledCount == 0 ? '0 items' : '$recycledCount items',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          onTap: () {
            Navigator.pop(context);
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const RecycleBinScreen()));
          },
        ),
        const Divider(),
        _DrawerItem(
            icon: const Icon(Icons.article, color: AppColors.iconDocuments),
            title: 'Documents',
            showMenu: true,
            onMenuSelected: (val) =>
                handleAction(val, '/storage/emulated/0/Documents', 'Documents'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/documents');
            }),
        _DrawerItem(
            icon: const Icon(Icons.videocam, color: AppColors.iconVideos),
            title: 'Videos',
            showMenu: true,
            onMenuSelected: (val) =>
                handleAction(val, '/storage/emulated/0/Movies', 'Videos'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/videos');
            }),
        _DrawerItem(
            icon: const Icon(Icons.music_note, color: AppColors.iconAudio),
            title: 'Audio',
            showMenu: true,
            onMenuSelected: (val) =>
                handleAction(val, '/storage/emulated/0/Music', 'Audio'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/audio');
            }),
        _DrawerItem(
            icon: const Icon(Icons.image, color: AppColors.iconImages),
            title: 'Images',
            showMenu: true,
            onMenuSelected: (val) =>
                handleAction(val, '/storage/emulated/0/Pictures', 'Images'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/images');
            }),
        _DrawerItem(
            icon: const Icon(Icons.download, color: AppColors.folderAmber),
            title: 'Downloads',
            showMenu: true,
            onMenuSelected: (val) =>
                handleAction(val, '/storage/emulated/0/Download', 'Downloads'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const BrowserScreen(
                          path: '/storage/emulated/0/Download',
                          title: 'Downloads')));
            }),
      ],
    );
  }
}

class _StorageItem extends StatelessWidget {
  final dynamic info;
  const _StorageItem({required this.info});
  @override
  Widget build(BuildContext context) {
    final pct = info.usedPercent;
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, '/browser');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          const Icon(Icons.storage, color: AppColors.textSecondary, size: 24),
          const SizedBox(width: 16),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Main storage',
                          style: TextStyle(
                              fontSize: 14, color: AppColors.textPrimary)),
                      Text('${(pct * 100).round()}%',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                    ]),
                const SizedBox(height: 4),
                ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: AppColors.divider,
                        color: pct > 0.85
                            ? AppColors.storageWarning
                            : AppColors.accent,
                        minHeight: 3)),
              ])),
        ]),
      ),
    );
  }
}

class _FavoritesTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favs = ref.watch(favoritesProvider);
    final sorted = [...favs]
      ..sort((a, b) => a.isPinned == b.isPinned ? 0 : (a.isPinned ? -1 : 1));
    return Column(children: [
      Expanded(
          child: sorted.isEmpty
              ? const Center(
                  child: Text('No favorites yet',
                      style: TextStyle(color: AppColors.textSecondary)))
              : ListView.builder(
                  itemCount: sorted.length,
                  itemBuilder: (_, i) {
                    final f = sorted[i];
                    return ListTile(
                        dense: true,
                        leading: Icon(Icons.folder,
                            color: f.isPinned
                                ? AppColors.premium
                                : AppColors.folderAmber),
                        title: Text(f.name,
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.textPrimary)),
                        trailing:
                            Row(mainAxisSize: MainAxisSize.min, children: [
                          if (f.isPinned)
                            const Padding(
                                padding: EdgeInsets.only(right: 4),
                                child: Icon(Icons.push_pin,
                                    size: 15, color: AppColors.premium)),
                          PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert,
                                  size: 18, color: AppColors.textSecondary),
                              onSelected: (v) =>
                                  _handleFavoriteAction(context, ref, v, f),
                              itemBuilder: (_) => [
                                    const PopupMenuItem(
                                        value: 'pin', child: Text('Pin/Unpin')),
                                    const PopupMenuItem(
                                        value: 'remove', child: Text('Remove'))
                                  ])
                        ]),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BrowserScreen(
                                      path: f.path, title: f.name)));
                        });
                  })),
      TextButton(
          onPressed: () {},
          child: const Text('EDIT',
              style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1))),
    ]);
  }

  void _handleFavoriteAction(
      BuildContext context, WidgetRef ref, String action, var item) {
    if (action == 'pin')
      ref.read(favoritesProvider.notifier).togglePin(item.path);
    else if (action == 'remove') {
      ref.read(favoritesProvider.notifier).remove(item.path);
      ref.read(recycleBinProvider.notifier).add(item.path, item.name);
    }
  }
}

class _HistoryTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historyProvider);
    return Column(children: [
      Expanded(
          child: history.isEmpty
              ? const Center(
                  child: Text('No history',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 14)))
              : ListView.builder(
                  itemCount: history.length,
                  itemBuilder: (_, i) {
                    final h = history[i];
                    return _DrawerItem(
                        icon: const Icon(Icons.folder,
                            color: AppColors.folderAmber),
                        title: h.name,
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => BrowserScreen(
                                      path: h.path, title: h.name)));
                        });
                  })),
      TextButton(
          onPressed: () => ref.read(historyProvider.notifier).clear(),
          child: const Text('CLEAR',
              style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1))),
    ]);
  }
}

class _DrawerItem extends StatelessWidget {
  final Widget icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showMenu;
  final Function(String)? onMenuSelected;
  const _DrawerItem(
      {required this.icon,
      required this.title,
      this.trailing,
      this.onTap,
      this.showMenu = false,
      this.onMenuSelected});
  @override
  Widget build(BuildContext context) {
    return ListTile(
        leading: icon,
        title: Text(title,
            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary)),
        trailing: showMenu
            ? PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert,
                    size: 18, color: AppColors.textSecondary),
                onSelected: (val) => onMenuSelected?.call(val),
                itemBuilder: (_) => const [
                      PopupMenuItem(value: 'pin', child: Text('Pin')),
                      PopupMenuItem(value: 'remove', child: Text('Remove'))
                    ])
            : trailing,
        onTap: onTap,
        dense: true);
  }
}

class _PremiumBanner extends StatelessWidget {
  const _PremiumBanner();
  @override
  Widget build(BuildContext context) {
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.divider))),
        child: GestureDetector(
            onTap: () {},
            child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.workspace_premium,
                      color: AppColors.premium, size: 18),
                  SizedBox(width: 6),
                  Text('UPGRADE TO PREMIUM',
                      style: TextStyle(
                          color: AppColors.premium,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 0.8))
                ])));
  }
}
