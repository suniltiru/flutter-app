import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../client/widgets/bottom_navigation.dart';
import 'home_screen.dart';
import 'explore_screen.dart';
import '../../chat/screens/simple_chat_list_screen.dart';
import 'bookings_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode(context);

    return Consumer<NavigationProvider>(
      builder: (context, navigationProvider, child) {
        return PopScope(
          canPop: false,
          child: Scaffold(
            backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
            body: IndexedStack(
              index: navigationProvider.currentIndex,
              children: const [
                HomeScreen(),
                ExploreScreen(),
                BookingsScreen(),
                SimpleChatListScreen(),
                ProfileScreen(),
              ],
            ),
            bottomNavigationBar: BottomNavigation(
              currentIndex: navigationProvider.currentIndex,
              onTap: (index) {
                navigationProvider.setCurrentIndex(index);
              },
            ),
          ),
        );
      },
    );
  }
}
