import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

class FilterSortSheet extends StatelessWidget {
  final String currentViewMode;
  final String currentSortBy;
  final bool sortAsc;
  final bool showHidden;
  final Function(String) onViewMode;
  final Function(String) onSortBy;
  final VoidCallback onToggleSortOrder;
  final VoidCallback onToggleHidden;

  const FilterSortSheet({
    super.key,
    required this.currentViewMode,
    required this.currentSortBy,
    required this.sortAsc,
    required this.showHidden,
    required this.onViewMode,
    required this.onSortBy,
    required this.onToggleSortOrder,
    required this.onToggleHidden,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Apply to all folders
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Apply to all folders',
                  style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
              Checkbox(value: false, onChanged: (_) {}),
            ],
          ),
          const Divider(),
          const SizedBox(height: 8),

          // View section
          const Text('View',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent)),
          const SizedBox(height: 12),
          Row(
            children: [
              _ViewOption(
                icon: Icons.view_list,
                selected: currentViewMode == AppConstants.viewList,
                onTap: () => onViewMode(AppConstants.viewList),
              ),
              const SizedBox(width: 16),
              _ViewOption(
                icon: Icons.grid_view,
                selected: currentViewMode == AppConstants.viewGrid,
                onTap: () => onViewMode(AppConstants.viewGrid),
              ),
              const SizedBox(width: 16),
              _ViewOption(
                icon: Icons.view_headline,
                selected: currentViewMode == AppConstants.viewDetail,
                onTap: () => onViewMode(AppConstants.viewDetail),
              ),
              const SizedBox(width: 24),
              _ViewOption(
                icon: Icons.image,
                selected: false,
                onTap: () {},
              ),
              const SizedBox(width: 16),
              _ViewOption(
                icon: Icons.image_outlined,
                selected: false,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          // Sort section
          const Text('Sort',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _showSortMenu(context),
            child: Row(
              children: [
                Text(
                  _sortLabel(currentSortBy),
                  style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                ),
                const SizedBox(width: 4),
                Icon(
                  sortAsc ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 14,
                  color: AppColors.accent,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),

          // Others section
          const Text('Others',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent)),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Show hidden files',
                  style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
              Checkbox(value: showHidden, onChanged: (_) => onToggleHidden()),
            ],
          ),
        ],
      ),
    );
  }

  String _sortLabel(String sort) {
    switch (sort) {
      case AppConstants.sortName: return 'Name';
      case AppConstants.sortDate: return 'Date';
      case AppConstants.sortSize: return 'Size';
      case AppConstants.sortType: return 'Type';
      default: return 'Name';
    }
  }

  void _showSortMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Name'),
            trailing: currentSortBy == AppConstants.sortName
                ? const Icon(Icons.check, color: AppColors.accent)
                : null,
            onTap: () {
              onSortBy(AppConstants.sortName);
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text('Date'),
            trailing: currentSortBy == AppConstants.sortDate
                ? const Icon(Icons.check, color: AppColors.accent)
                : null,
            onTap: () {
              onSortBy(AppConstants.sortDate);
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text('Size'),
            trailing: currentSortBy == AppConstants.sortSize
                ? const Icon(Icons.check, color: AppColors.accent)
                : null,
            onTap: () {
              onSortBy(AppConstants.sortSize);
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: const Text('Type'),
            trailing: currentSortBy == AppConstants.sortType
                ? const Icon(Icons.check, color: AppColors.accent)
                : null,
            onTap: () {
              onSortBy(AppConstants.sortType);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

class _ViewOption extends StatelessWidget {
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ViewOption({required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 20, height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.accent : AppColors.textSecondary,
                width: 2,
              ),
              color: selected ? AppColors.accent : Colors.transparent,
            ),
            child: selected
                ? const Icon(Icons.check, size: 12, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 6),
          Icon(icon, size: 22, color: AppColors.textPrimary),
        ],
      ),
    );
  }
}
