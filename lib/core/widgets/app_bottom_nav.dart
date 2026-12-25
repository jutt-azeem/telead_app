import 'package:flutter/material.dart';
import '../constants/course_colors.dart';
import '../screens/inbox_screen.dart';
import '../../features/my_courses/my_courses_screen.dart';
import '../../features/payment/transactions_screen.dart';

/// Bottom navigation bar (Home, My Courses, Inbox, Transaction, Profile).
/// Profile comes in later days.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  const AppBottomNav({super.key, this.currentIndex = 0});

  void _open(BuildContext context, Widget page) {
    final route = MaterialPageRoute(builder: (_) => page);
    // From Home we push; between other tabs we replace, so Home stays below.
    if (currentIndex == 0) {
      Navigator.push(context, route);
    } else {
      Navigator.pushReplacement(context, route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.background,
      elevation: 0,
      selectedItemColor: AppColors.teal,
      unselectedItemColor: AppColors.navy,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w800),
      onTap: (i) {
        if (i == currentIndex) return;
        if (i == 1) {
          _open(context, const MyCoursesScreen());
        } else if (i == 2) {
          _open(context, const InboxScreen());
        } else if (i == 3) {
          _open(context, const TransactionsScreen());
        } else if (i == 0 && Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('This tab will be built in a later day')));
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'HOME'),
        BottomNavigationBarItem(icon: Icon(Icons.description_outlined), label: 'MY COURSES'),
        BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'INBOX'),
        BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined), label: 'TRANSACTION'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'PROFILE'),
      ],
    );
  }
}