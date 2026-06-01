import 'package:flutter/material.dart';
import 'dashboard/dashboard_tab.dart';
import 'journal/journal_tab.dart';
import 'coach/coach_tab.dart';
import 'profile/profile_tab.dart';

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _currentIndex = 0;

  late final List<Widget> _tabs = [
    DashboardTab(onViewPlan: () {
      setState(() {
        _currentIndex = 1;
      });
    }),
    const JournalTab(),
    const CoachTab(),
    const ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Today'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Journal'),
          BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Coach'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
