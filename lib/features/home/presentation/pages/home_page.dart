import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../calendar/presentation/pages/calendar_page.dart';
import '../../../calendar/presentation/state/calendar_providers.dart';
import '../../../chat/presentation/pages/chat_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../widgets/home_bottom_nav_bar.dart';
import 'feed_view.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  static const routeName = '/home';

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _currentIndex = 0;

  void _onSelectTab(int index) {
    if (index == 0 || index == 1) {
      ref.invalidate(calendarRecipesProvider);
    }
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);
    final pages = <Widget>[
      FeedView(onNavigateToTab: _onSelectTab),
      const CalendarPage(),
      const ChatPage(),
      const ProfilePage(),
    ];
    final navItems = [
      HomeBottomNavBarItem(
        label: l10n.navHome,
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded,
      ),
      HomeBottomNavBarItem(
        label: l10n.navCalendar,
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month_rounded,
      ),
      HomeBottomNavBarItem(
        label: l10n.navChat,
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome,
      ),
      HomeBottomNavBarItem(
        label: l10n.navProfile,
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: _currentIndex,
        items: navItems,
        onTap: _onSelectTab,
      ),
    );
  }
}
