import 'package:flutter/material.dart';

class CategoryItem {
  final String id;
  final String label;
  final Widget icon;
  final String? subtitle;
  final String? route;

  const CategoryItem({
    required this.id,
    required this.label,
    required this.icon,
    this.subtitle,
    this.route,
  });
}

class MediaFolder {
  final String name;
  final String path;
  final int fileCount;
  final String? thumbnailPath;

  const MediaFolder({
    required this.name,
    required this.path,
    required this.fileCount,
    this.thumbnailPath,
  });
}
