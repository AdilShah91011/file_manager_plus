import 'package:file_manager_plus/presentation/screens/premium/upgrade_premium.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final today = DateFormat('MMM d, yyyy').format(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ── Premium ──────────────────────────────────────────────────────
          _SectionHeader('Premium'),
          _TappableTile('Upgrade to Premium', onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context)=>UpgradePremiumScreen()));
          }),

          // ── General Settings ─────────────────────────────────────────────
          _SectionHeader('General Settings'),
          _TappableTile('Default apps', onTap: () {}),
          _TappableTile('Built-in apps', onTap: () {}),

          // ── Temporary files ───────────────────────────────────────────────
          _SectionHeader('Temporary files'),
          _TappableTile('Temporary files', onTap: () {}),

          // ── Recycle Bin Settings ──────────────────────────────────────────
          _SectionHeader('Recycle Bin Settings'),
          _CheckboxTile(
            title: 'Use Recycle bin by default',
            value: s.useRecycleBin,
            onChanged: (_) => notifier.toggleUseRecycleBin(),
          ),
          _CheckboxTile(
            title: 'Show recycle confirmation',
            value: s.showBinConfirmation,
            onChanged: (_) => notifier.toggleBinConfirmation(),
          ),

          // ── Notification Settings ─────────────────────────────────────────
          _SectionHeader('Notification Settings'),
          const ListTile(
            title: Text('Storage is full',
                style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
            subtitle: Text('Show when the storage is over 98% full',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            tileColor: Colors.white,
          ),
          const Divider(height: 1),

          // ── Advanced Settings ─────────────────────────────────────────────
          _SectionHeader('Advanced Settings'),
          _CheckboxTile(
            title: 'Always show nav icon (≡)',
            value: false,
            onChanged: (_) {},
          ),
          _CheckboxTile(
            title: 'Detect USB connection',
            value: s.detectUsb,
            onChanged: (_) => notifier.toggleDetectUsb(),
          ),
          _CheckboxTile(
            title: 'Show history',
            value: s.showHistory,
            onChanged: (_) => notifier.toggleShowHistory(),
          ),
          _CheckboxTile(
            title: 'Show system storage',
            value: s.showSystemStorage,
            onChanged: (_) => notifier.toggleSystemStorage(),
          ),
          _CheckboxTile(
            title: 'Show dual storage',
            value: s.showDualStorage,
            onChanged: (_) => notifier.toggleDualStorage(),
          ),
          _ValueTile(
            title: 'File size unit',
            value: s.fileSizeUnit,
            onTap: () => _showFileSizeUnitPicker(context, ref),
          ),
          _ValueTile(
            title: 'Music player engine',
            value: s.musicPlayerEngine,
            onTap: () {},
          ),
          _ValueTile(
            title: 'Date format',
            value: today,
            onTap: () {},
          ),

          // ── Show advanced menus ───────────────────────────────────────────
          _SectionHeader('Show advanced menus'),
          _CheckboxTile(
            title: 'Add Bookmark',
            value: true,
            onChanged: (_) {},
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  static void _showFileSizeUnitPicker(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('File size unit'),
        children: ['B', 'KB', 'MB', 'GB'].map((u) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context),
            child: Text(u),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.accent,
        ),
      ),
    );
  }
}

class _TappableTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _TappableTile(this.title, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          tileColor: Colors.white,
          title: Text(title,
              style: const TextStyle(
                  fontSize: 14, color: AppColors.textPrimary)),
          onTap: onTap,
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _CheckboxTile extends StatelessWidget {
  final String title;
  final bool value;
  final Function(bool?) onChanged;
  const _CheckboxTile(
      {required this.title, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CheckboxListTile(
          tileColor: Colors.white,
          title: Text(title,
              style: const TextStyle(
                  fontSize: 14, color: AppColors.textPrimary)),
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.accent,
          controlAffinity: ListTileControlAffinity.trailing,
          checkboxShape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

class _ValueTile extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;
  const _ValueTile(
      {required this.title, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          tileColor: Colors.white,
          title: Text(title,
              style: const TextStyle(
                  fontSize: 14, color: AppColors.textPrimary)),
          subtitle: Text(value,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textSecondary)),
          onTap: onTap,
        ),
        const Divider(height: 1),
      ],
    );
  }
}
