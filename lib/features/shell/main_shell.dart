import 'package:flutter/material.dart';
import 'package:urban_hub/features/bookings/bookings_page.dart';
import 'package:urban_hub/features/explore/explore_page.dart';
import 'package:urban_hub/features/home/home_page.dart';
import 'package:urban_hub/features/profile/profile_page.dart';
import 'package:urban_hub/features/shell/shell_scope.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      goTo: (index) => setState(() => _index = index),
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [
            HomePage(),
            BookingsPage(),
            ExplorePage(),
            ProfilePage(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
            NavigationDestination(
              icon: Icon(Icons.confirmation_number_outlined),
              selectedIcon: Icon(Icons.confirmation_number_rounded),
              label: 'Bookings',
            ),
            NavigationDestination(icon: Icon(Icons.explore_rounded), label: 'Explore'),
            NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
