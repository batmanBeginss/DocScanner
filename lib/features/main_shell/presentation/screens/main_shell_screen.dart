import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/navigation/app_bottom_tab_bar.dart';
import '../../../documents/presentation/screens/documents_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../scan/presentation/screens/scan_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  final GlobalKey<HomeScreenState> _homeKey = GlobalKey<HomeScreenState>();

  late final List<Widget> _tabs = [
    HomeScreen(key: _homeKey, onNavigateToTab: _setTab),
    ScanScreen(
      onCancel: () => _setTab(0),
    ),
    const DocumentsScreen(),
  ];

  void _setTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: AppBottomTabBar(
        currentIndex: _currentIndex,
        onHomeTap: () => _setTab(0),
        onScanTap: () => _setTab(1),
        onDocumentsTap: () => _setTab(2),
      ),
    );
  }
}