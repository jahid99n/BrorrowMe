import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import 'chat_screen.dart';
import 'home_screen.dart';
import 'post_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

/// Holds the 5 bottom-navigation tabs: Home, Search, Post (+), Chat, Profile.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => Scaffold(
        body: IndexedStack(
          index: app.tab,
          children: const [
            HomeScreen(),
            SearchScreen(),
            PostScreen(),
            ChatListScreen(),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: const BottomNav(),
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to app state so the highlighted tab always matches the open page.
    return ListenableBuilder(listenable: app, builder: (context, _) => _bar());
  }

  Widget _bar() {
    Widget item(int i, IconData icon, IconData active, String label) {
      final sel = app.tab == i;
      return Expanded(
        child: InkWell(
          onTap: () => app.goTab(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(sel ? active : icon, color: sel ? AppColors.darkTeal : AppColors.grey, size: 24),
              const SizedBox(height: 2),
              Text(label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: sel ? AppColors.darkTeal : AppColors.grey,
                    fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                  )),
            ]),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(children: [
            item(0, Icons.home_outlined, Icons.home, 'Home'),
            item(1, Icons.search, Icons.search, 'Search'),
            Expanded(
              child: Center(
                child: Material(
                  color: AppColors.teal,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => app.goTab(2),
                    child: const SizedBox(
                      width: 50,
                      height: 50,
                      child: Icon(Icons.add, color: Colors.white, size: 28),
                    ),
                  ),
                ),
              ),
            ),
            item(3, Icons.chat_bubble_outline, Icons.chat_bubble, 'Chat'),
            item(4, Icons.person_outline, Icons.person, 'Profile'),
          ]),
        ),
      ),
    );
  }
}
