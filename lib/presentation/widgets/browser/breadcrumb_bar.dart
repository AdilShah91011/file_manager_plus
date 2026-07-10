import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import '../../../core/theme/app_colors.dart';

class BreadcrumbBar extends StatelessWidget {
  final List<String> paths;
  final String rootPath;
  final Function(String) onTap;
  final String? storageLabel;

  const BreadcrumbBar({
    super.key,
    required this.paths,
    required this.rootPath,
    required this.onTap,
    this.storageLabel,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          // Home icon
          GestureDetector(
            onTap: () => onTap(rootPath),
            child: const Icon(Icons.home, color: Colors.red, size: 22),
          ),
          for (var i = 0; i < paths.length; i++) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4),
              child: Icon(Icons.chevron_right,
                  size: 18, color: AppColors.textSecondary),
            ),
            GestureDetector(
              onTap: () => onTap(paths[i]),
              child: i == 0
                  ? const Icon(Icons.storage, color: AppColors.textSecondary, size: 22)
                  : Text(
                      p.basename(paths[i]),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
