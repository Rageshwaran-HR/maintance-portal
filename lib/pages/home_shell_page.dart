import 'package:flutter/material.dart';

import '../models/maintenance_models.dart';
import '../utils/date_utils.dart';
import '../widgets/motion_widgets.dart';
import 'analytics_page.dart';
import 'dashboard_page.dart';
import 'history_page.dart';
import 'team_page.dart';
import 'work_orders_page.dart';

enum PortalSection {
  dashboard,
  analytics,
  workOrders,
  history,
  team,
}

extension PortalSectionX on PortalSection {
  String get label {
    switch (this) {
      case PortalSection.dashboard:
        return 'Dashboard';
      case PortalSection.analytics:
        return 'Analytics';
      case PortalSection.workOrders:
        return 'Work Orders';
      case PortalSection.history:
        return 'History';
      case PortalSection.team:
        return 'Team';
    }
  }

  IconData get icon {
    switch (this) {
      case PortalSection.dashboard:
        return Icons.space_dashboard_outlined;
      case PortalSection.analytics:
        return Icons.auto_graph_rounded;
      case PortalSection.workOrders:
        return Icons.assignment_outlined;
      case PortalSection.history:
        return Icons.history_rounded;
      case PortalSection.team:
        return Icons.groups_rounded;
    }
  }
}

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({
    super.key,
    required this.employeeId,
    required this.notifications,
    required this.workOrders,
    required this.onLogout,
  });

  final String employeeId;
  final List<NotificationRecord> notifications;
  final List<WorkOrderRecord> workOrders;
  final VoidCallback onLogout;

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  PortalSection _selectedSection = PortalSection.dashboard;

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Do you want to logout from this device?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      widget.onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;
    final page = _buildCurrentPage();

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: Text(_selectedSection.label),
              actions: [
                IconButton(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout_rounded),
                ),
              ],
            ),
      drawer: isDesktop ? null : _MobileDrawer(
        employeeId: widget.employeeId,
        selectedSection: _selectedSection,
        onSelect: (section) {
          Navigator.of(context).pop();
          setState(() => _selectedSection = section);
        },
        onLogout: _confirmLogout,
        openNotificationCount: widget.notifications.where((item) => item.isOpen).length,
        openWorkOrderCount: widget.workOrders.where((item) => item.isOpen).length,
      ),
      body: SafeArea(
        child: Row(
          children: [
            if (isDesktop)
              DelayedSlideFade(
                delay: const Duration(milliseconds: 80),
                child: _DesktopSidebar(
                  employeeId: widget.employeeId,
                  selectedSection: _selectedSection,
                  onSelect: (section) => setState(() => _selectedSection = section),
                  onLogout: _confirmLogout,
                  openNotificationCount: widget.notifications.where((item) => item.isOpen).length,
                  openWorkOrderCount: widget.workOrders.where((item) => item.isOpen).length,
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isDesktop)
                    DelayedSlideFade(
                      delay: const Duration(milliseconds: 110),
                      child: _PageTopBar(
                        title: _selectedSection.label,
                        subtitle: 'Employee ${widget.employeeId}  |  ${formatDate(DateTime.now())}',
                        onLogout: _confirmLogout,
                      ),
                    ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 360),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        final slideAnimation = Tween<Offset>(
                          begin: const Offset(0.03, 0),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                        );
                        final scaleAnimation = Tween<double>(
                          begin: 0.985,
                          end: 1,
                        ).animate(
                          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
                        );
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: slideAnimation,
                            child: ScaleTransition(scale: scaleAnimation, child: child),
                          ),
                        );
                      },
                      child: KeyedSubtree(
                        key: ValueKey(_selectedSection),
                        child: page,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_selectedSection) {
      case PortalSection.dashboard:
        return DashboardPage(
          notifications: widget.notifications,
          workOrders: widget.workOrders,
        );
      case PortalSection.analytics:
        return AnalyticsPage(
          notifications: widget.notifications,
          workOrders: widget.workOrders,
        );
      case PortalSection.workOrders:
        return WorkOrdersPage(workOrders: widget.workOrders);
      case PortalSection.history:
        return HistoryPage(
          notifications: widget.notifications,
          workOrders: widget.workOrders,
        );
      case PortalSection.team:
        return TeamPage(
          workOrders: widget.workOrders,
          notifications: widget.notifications,
        );
    }
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.employeeId,
    required this.selectedSection,
    required this.onSelect,
    required this.onLogout,
    required this.openNotificationCount,
    required this.openWorkOrderCount,
  });

  final String employeeId;
  final PortalSection selectedSection;
  final ValueChanged<PortalSection> onSelect;
  final VoidCallback onLogout;
  final int openNotificationCount;
  final int openWorkOrderCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD9E2EE)),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              gradient: LinearGradient(
                colors: [Color(0xFF1A3659), Color(0xFF2E639F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Maintenance Portal',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  employeeId,
                  style: TextStyle(color: Colors.white.withOpacity(0.86)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                for (final section in PortalSection.values)
                  _SidebarItem(
                    section: section,
                    selected: section == selectedSection,
                    onTap: () => onSelect(section),
                    badge: switch (section) {
                      PortalSection.dashboard => openNotificationCount + openWorkOrderCount,
                      PortalSection.workOrders => openWorkOrderCount,
                      _ => null,
                    },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: FilledButton.tonalIcon(
              onPressed: onLogout,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 46),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer({
    required this.employeeId,
    required this.selectedSection,
    required this.onSelect,
    required this.onLogout,
    required this.openNotificationCount,
    required this.openWorkOrderCount,
  });

  final String employeeId;
  final PortalSection selectedSection;
  final ValueChanged<PortalSection> onSelect;
  final VoidCallback onLogout;
  final int openNotificationCount;
  final int openWorkOrderCount;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: const Color(0xFFEEF4FC),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Maintenance Portal',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text('Employee $employeeId'),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(8),
                children: [
                  for (final section in PortalSection.values)
                    _SidebarItem(
                      section: section,
                      selected: selectedSection == section,
                      onTap: () => onSelect(section),
                      badge: switch (section) {
                        PortalSection.dashboard => openNotificationCount + openWorkOrderCount,
                        PortalSection.workOrders => openWorkOrderCount,
                        _ => null,
                      },
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Logout'),
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({
    required this.section,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final PortalSection section;
  final bool selected;
  final VoidCallback onTap;
  final int? badge;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final highlight = widget.selected || _hovered;

    return HoverLift(
      enabled: !widget.selected,
      lift: 2.6,
      scale: 1.004,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: widget.selected
                ? const Color(0xFFE8F0FC)
                : _hovered
                    ? const Color(0xFFF2F6FC)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: Icon(
              widget.section.icon,
              color: widget.selected ? const Color(0xFF285B9F) : const Color(0xFF54657D),
            ),
            title: Text(
              widget.section.label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: widget.selected ? const Color(0xFF285B9F) : const Color(0xFF304258),
              ),
            ),
            trailing: widget.badge == null
                ? null
                : AnimatedScale(
                    duration: const Duration(milliseconds: 180),
                    scale: highlight ? 1 : 0.96,
                    curve: Curves.easeOutCubic,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: widget.selected
                            ? const Color(0xFF285B9F)
                            : highlight
                                ? const Color(0xFFCEDBF0)
                                : const Color(0xFFE5ECF7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${widget.badge}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: widget.selected ? Colors.white : const Color(0xFF425269),
                        ),
                      ),
                    ),
                  ),
            onTap: widget.onTap,
          ),
        ),
      ),
    );
  }
}

class _PageTopBar extends StatelessWidget {
  const _PageTopBar({
    required this.title,
    required this.subtitle,
    required this.onLogout,
  });

  final String title;
  final String subtitle;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
