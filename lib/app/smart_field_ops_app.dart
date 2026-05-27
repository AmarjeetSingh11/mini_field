import 'package:flutter/material.dart';

import '../core/state/field_ops_controller.dart';
import '../core/state/field_ops_scope.dart';
import '../core/theme/field_ops_theme.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/issues/presentation/issue_log_screen.dart';
import '../features/missions/presentation/mission_planner_screen.dart';
import '../features/reports/presentation/reports_screen.dart';
import '../features/robot_status/presentation/robot_status_screen.dart';

class SmartFieldOpsApp extends StatefulWidget {
  const SmartFieldOpsApp({super.key});

  @override
  State<SmartFieldOpsApp> createState() => _SmartFieldOpsAppState();
}

class _SmartFieldOpsAppState extends State<SmartFieldOpsApp> {
  late final FieldOpsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FieldOpsController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FieldOpsScope(
      controller: _controller,
      child: MaterialApp(
        title: 'Smart Field Ops',
        debugShowCheckedModeBanner: false,
        theme: FieldOpsTheme.light(),
        home: const _AppRoot(),
      ),
    );
  }
}

class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    final controller = FieldOpsScope.watch(context);

    if (!controller.isAuthenticated) {
      return const AuthScreen();
    }

    return const _FieldOpsShell();
  }
}

class _FieldOpsShell extends StatelessWidget {
  const _FieldOpsShell();

  static const _titles = [
    'Dashboard',
    'Missions',
    'Robot',
    'Reports',
    'Issues',
  ];

  static const _screens = [
    DashboardScreen(),
    MissionPlannerScreen(),
    RobotStatusScreen(),
    ReportsScreen(),
    IssueLogScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = FieldOpsScope.watch(context);
    final selectedTab = controller.selectedTab;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[selectedTab]),
        actions: [
          IconButton(
            tooltip: controller.isOnline ? 'Go offline' : 'Go online',
            onPressed: controller.toggleConnectivity,
            icon: Icon(controller.isOnline ? Icons.wifi : Icons.wifi_off),
          ),
          IconButton(
            tooltip: 'Sync now',
            onPressed: controller.pendingSyncCount == 0 || !controller.isOnline
                ? null
                : () {
                    controller.syncNow();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('All pending items synced')),
                    );
                  },
            icon: Badge.count(
              count: controller.pendingSyncCount,
              isLabelVisible: controller.pendingSyncCount > 0,
              child: const Icon(Icons.sync),
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: controller.signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!controller.isOnline) const _OfflineBanner(),
          Expanded(child: _screens[selectedTab]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: controller.selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Missions',
          ),
          NavigationDestination(
            icon: Icon(Icons.memory_outlined),
            selectedIcon: Icon(Icons.memory),
            label: 'Robot',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.report_problem_outlined),
            selectedIcon: Icon(Icons.report_problem),
            label: 'Issues',
          ),
        ],
      ),
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      color: colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.cloud_off, color: colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Offline mode: work is saved locally and will sync later.',
              style: TextStyle(
                color: colorScheme.onErrorContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
