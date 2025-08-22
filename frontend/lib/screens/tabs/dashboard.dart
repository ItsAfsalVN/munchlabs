import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:munchlabs/components/ui/nav_item.dart';
import 'package:munchlabs/screens/tabs/home_screen.dart';
import 'package:munchlabs/screens/tabs/recent_screen.dart';
import 'package:munchlabs/screens/tabs/settings_screen.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  }

  final screens = [RecentScreen(), HomeScreen(), SettingsScreen()];
  int selectedIndex = 1;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: screens[selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: colors.primary),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            spacing: 8,
            children: [
              NavItem(
                icon: Icons.history,
                label: 'Recent',
                index: 0,
                isSelected: selectedIndex == 0,
                onTap: () => {
                  setState(() {
                    selectedIndex = 0;
                  }),
                },
              ),
              NavItem(
                icon: Icons.home,
                label: 'Home',
                index: 1,
                isSelected: selectedIndex == 1,
                onTap: () => {
                  setState(() {
                    selectedIndex = 1;
                  }),
                },
              ),
              NavItem(
                icon: Icons.settings,
                label: 'Settings',
                index: 2,
                isSelected: selectedIndex == 2,
                onTap: () => {
                  setState(() {
                    selectedIndex = 2;
                  }),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
