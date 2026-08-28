import 'package:flutter/material.dart';

import 'friends_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  // Rebuilding ProfileScreen with a fresh key each time it's selected forces
  // it to reload its data, so edits made on the other tabs (movies, friends)
  // show up immediately instead of the stale snapshot from the last visit.
  Key _profileKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    final screens = [
      const HomeScreen(),
      const FriendsScreen(),
      ProfileScreen(key: _profileKey),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() {
            _index = index;
            if (index == 2) _profileKey = UniqueKey();
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.movie_outlined),
            selectedIcon: Icon(Icons.movie),
            label: 'Movies',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Friends',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
