import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/course_category.dart';
import '../models/mentor.dart';

/// Static demo data (will be replaced by Firebase in later days).
class DummyData {
  static const categories = <CourseCategory>[
    CourseCategory(name: '3D Design', icon: Icons.view_in_ar, color: Color(0xFFA06BB5)),
    CourseCategory(name: 'Graphic Design', icon: Icons.draw_outlined, color: Color(0xFF4A90E2)),
    CourseCategory(name: 'Web Development', icon: Icons.code, color: Color(0xFF3F51F5)),
    CourseCategory(name: 'SEO & Marketing', icon: Icons.account_tree_outlined, color: Color(0xFF1E9BFF)),
    CourseCategory(name: 'Finance & Accounting', icon: Icons.account_balance, color: Color(0xFF3B5A7A)),
    CourseCategory(name: 'Personal Development', icon: Icons.insights, color: Color(0xFFF5A623)),
    CourseCategory(name: 'Office Productivity', icon: Icons.settings_suggest, color: Color(0xFF1E9BFF)),
    CourseCategory(name: 'HR Management', icon: Icons.manage_search, color: Color(0xFF202244)),
  ];

  /// Names used by the Home "Categories" tabs.
  static const homeCategoryTabs = ['3D Design', 'Arts & Humanities', 'Graphic Design', 'Web Development', 'SEO & Marketing'];

  /// Filter chips on Home / Popular Courses.
  static const courseFilters = ['All', 'Graphic Design', '3D Design', 'Arts & Humanities', 'Programming', 'Web Development', 'SEO & Marketing'];

  static final courses = <Course>[
    Course(category: 'Graphic Design', title: 'Graphic Design Advanced', price: 28, oldPrice: 42, rating: 4.2, students: 7830, isBookmarked: true),
    Course(category: 'Graphic Design', title: 'Advertisement Design', price: 42, oldPrice: 61, rating: 3.9, students: 12680),
    Course(category: 'Programming', title: 'Graphic Design Advanced', price: 37, oldPrice: 41, rating: 4.2, students: 990, isBookmarked: true),
    Course(category: 'Web Development', title: 'Web Developer Concepts', price: 56, oldPrice: 71, rating: 4.9, students: 14580, isBookmarked: true),
    Course(category: 'SEO & Marketing', title: 'Digital Marketing Course', price: 48, oldPrice: 60, rating: 4.6, students: 8900),
  ];

  static const homeMentors = <Mentor>[
    Mentor(name: 'Sonja'),
    Mentor(name: 'Jensen'),
    Mentor(name: 'Victoria'),
    Mentor(name: 'Castaldo'),
  ];

  static const topMentors = <Mentor>[
    Mentor(name: 'William K. Olivas', field: '3D Design'),
    Mentor(name: 'Donald S. Channel', field: 'Arts & Humanities'),
    Mentor(name: 'Elvira E. Limones', field: 'Personal Development'),
    Mentor(name: 'Scott S. Simpson', field: 'SEO & Marketing'),
    Mentor(name: 'Patricia G. Peters', field: 'Office Productivity'),
    Mentor(name: 'Carmen P. Mercado', field: 'Web Development'),
  ];

  static const recentSearches = [
    '3D Design', 'Graphic Design', 'Programming', 'SEO & Marketing', 'Web Development',
    'Office Productivity', 'Personal Development', 'Finance & Accounting', 'HR Management',
  ];
}