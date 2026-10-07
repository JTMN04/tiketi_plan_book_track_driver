import 'package:flutter/material.dart';
import 'package:tiketi_plan_book_track_driver/screens/navigation/profile/profile_screen.dart';
import 'package:tiketi_plan_book_track_driver/screens/navigation/scanner/scanner.dart';
import 'package:tiketi_plan_book_track_driver/screens/navigation/schedule/schedule.dart';

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});
  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  int currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
        },
        indicatorColor: Color(0xFF1C3D6E),
        selectedIndex: currentPageIndex,
        destinations: <Widget>[
          NavigationDestination(
            selectedIcon: Icon(color: Colors.white, Icons.calendar_today),
            icon: Icon(Icons.calendar_today_outlined),
            label: 'Schedule',
          ),
          NavigationDestination(
            selectedIcon: Icon(color: Colors.white, Icons.navigation),
            icon: Icon(Icons.navigation_outlined),
            label: 'Map',
          ),
          NavigationDestination(
            selectedIcon: Icon(color: Colors.white, Icons.qr_code_scanner),
            icon: Icon(Icons.qr_code_scanner_outlined),
            label: 'Scanner',
          ),
          NavigationDestination(
            selectedIcon: Icon(color: Colors.white, Icons.person),
            icon: Icon(Icons.person_outlined),
            label: 'Profile',
          ),
        ],
      ),
      body: <Widget>[
        const Schedule(), //Home page//
        Container(),
        const Scanner(),
        const ProfileScreen(),
      ][currentPageIndex],
    );
  }
}
