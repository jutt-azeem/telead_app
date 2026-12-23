import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/catalog/app_notification.dart';
import '../models/catalog/course.dart';
import '../models/catalog/course_filter.dart';
import '../models/catalog/mentor.dart';
import 'catalog_repository.dart';

final catalogRepoProvider =
Provider((ref) => CatalogRepository(FirebaseFirestore.instance));

final authUserProvider =
StreamProvider<User?>((ref) => FirebaseAuth.instance.authStateChanges());
final uidProvider =
Provider<String?>((ref) => ref.watch(authUserProvider).value?.uid);

final coursesProvider = StreamProvider<List<Course>>(
        (ref) => ref.watch(catalogRepoProvider).watchCourses());
final mentorsProvider = StreamProvider<List<Mentor>>(
        (ref) => ref.watch(catalogRepoProvider).watchMentors());

final courseFilterProvider =
StateProvider<CourseFilter>((ref) => const CourseFilter());

final filteredCoursesProvider = Provider<AsyncValue<List<Course>>>((ref) {
  final filter = ref.watch(courseFilterProvider);
  return ref
      .watch(coursesProvider)
      .whenData((l) => l.where(filter.matches).toList());
});

final filteredMentorsProvider = Provider<AsyncValue<List<Mentor>>>((ref) {
  final q = ref.watch(courseFilterProvider).query.trim().toLowerCase();
  return ref.watch(mentorsProvider).whenData((l) => q.isEmpty
      ? l
      : l
      .where((m) =>
  m.name.toLowerCase().contains(q) ||
      m.title.toLowerCase().contains(q))
      .toList());
});

final bookmarkIdsProvider = StreamProvider<Set<String>>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(<String>{});
  return ref.watch(catalogRepoProvider).watchBookmarkIds(uid);
});

final bookmarkCategoryProvider = StateProvider<String>((ref) => 'All');

final bookmarkedCoursesProvider = Provider<AsyncValue<List<Course>>>((ref) {
  final courses = ref.watch(coursesProvider);
  final ids = ref.watch(bookmarkIdsProvider);
  if (courses.hasError) {
    return AsyncValue.error(
        courses.error!, courses.stackTrace ?? StackTrace.current);
  }
  if (ids.hasError) {
    return AsyncValue.error(ids.error!, ids.stackTrace ?? StackTrace.current);
  }
  final c = courses.value;
  final i = ids.value;
  if (c == null || i == null) return const AsyncValue.loading();
  return AsyncValue.data(c.where((x) => i.contains(x.id)).toList());
});

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final uid = ref.watch(uidProvider);
  if (uid == null) return Stream.value(const <AppNotification>[]);
  return ref.watch(catalogRepoProvider).watchNotifications(uid);
});