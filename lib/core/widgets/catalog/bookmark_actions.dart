import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/catalog/course.dart';
import '../../data/providers.dart';
import 'remove_bookmark_sheet.dart';

/// Not saved -> save instantly.
/// Already saved -> show Screen 27 confirmation sheet, remove only on "Yes, Remove".
Future<void> onBookmarkTap(
    BuildContext context, WidgetRef ref, Course course) async {
  final uid = ref.read(uidProvider);
  if (uid == null) return;
  final repo = ref.read(catalogRepoProvider);
  final saved = ref.read(bookmarkIdsProvider).value ?? <String>{};

  if (!saved.contains(course.id)) {
    await repo.addBookmark(uid, course.id);
    return;
  }
  final confirmed = await showRemoveBookmarkSheet(context, course);
  if (confirmed == true) {
    await repo.removeBookmark(uid, course.id);
  }
}