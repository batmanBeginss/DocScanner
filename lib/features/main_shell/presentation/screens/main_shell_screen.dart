import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_scheme.dart';
import '../../../../core/widgets/navigation/app_bottom_tab_bar.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../scan/presentation/screens/capture_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  late final List<Widget> _tabs = [
    HomeScreen(onNavigateToTab: _setTab),
    CaptureScreen(onCancel: () => _setTab(0), onSessionComplete: () => _setTab(0)),
    const SettingsScreen(),
  ];

  void _setTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: IndexedStack(index: _currentIndex, children: _tabs),
      // Hidden on the Scan tab (index 1) — the nav bar was overlapping
      // the camera preview/shutter controls with no way to see past it.
      bottomNavigationBar: _currentIndex == 1
          ? null
          : AppBottomTabBar(
        currentIndex: _currentIndex,
        onHomeTap: () => _setTab(0),
        onScanTap: () => _setTab(1),
        onSettingsTap: () => _setTab(2),
      ),
    );
  }
}