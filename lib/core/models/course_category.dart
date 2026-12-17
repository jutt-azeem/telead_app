import 'package:flutter/material.dart';

/// A course category (icon is a placeholder for the UI Kit illustration).
class CourseCategory {
  final String name;
  final IconData icon;
  final Color color;

  const CourseCategory(
      {required this.name, required this.icon, required this.color});
}