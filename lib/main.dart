import 'package:flutter/material.dart';

import 'data/mock_data.dart';
import 'pages/home_shell_page.dart';
import 'pages/login_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MaintenancePortalApp());
}

class MaintenancePortalApp extends StatefulWidget {
  const MaintenancePortalApp({super.key});

  @override
  State<MaintenancePortalApp> createState() => _MaintenancePortalAppState();
}

class _MaintenancePortalAppState extends State<MaintenancePortalApp> {
  String? _employeeId;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maintenance Portal',
      theme: buildAppTheme(),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _employeeId == null
            ? LoginPage(
                key: const ValueKey('login-page'),
                onLoginSuccess: (employeeId) => setState(() => _employeeId = employeeId),
              )
            : HomeShellPage(
                key: const ValueKey('home-shell'),
                employeeId: _employeeId!,
                notifications: MockDataRepository.notifications,
                workOrders: MockDataRepository.workOrders,
                onLogout: () => setState(() => _employeeId = null),
              ),
      ),
    );
  }
}
