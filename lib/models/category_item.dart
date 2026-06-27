import 'package:flutter/material.dart';

class CategoryItem {
  const CategoryItem({
    required this.label,
    required this.icon,
    this.isSelected = false,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
}
