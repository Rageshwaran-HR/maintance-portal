import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/maintenance_models.dart';
import '../utils/date_utils.dart';
import '../widgets/motion_widgets.dart';
import 'notification_detail_page.dart';
import 'work_order_detail_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.notifications,
    required this.workOrders,
  });

  final List<NotificationRecord> notifications;
  final List<WorkOrderRecord> workOrders;

  @override
  Widget build(BuildContext context) {
    final openNotifications = notifications.where((item) => item.isOpen).toList();
    final openWorkOrders = workOrders.where((item) => item.isOpen).toList();
    final closedOrders = workOrders.where((item) => !item.isOpen).length;
    final closureRate = _buildClosureRate();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
      children: [
        DelayedSlideFade(
          delay: const Duration(milliseconds: 70),
          child: _HeroDashboardCard(
            openNotifications: openNotifications.length,
            openWorkOrders: openWorkOrders.length,
            closureRate: closureRate,
          ),
        ),
        const SizedBox(height: 14),
        DelayedSlideFade(
          delay: const Duration(milliseconds: 120),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 980;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _NotificationPanel(items: openNotifications),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: _WorkOrderPanel(items: openWorkOrders),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _SideInsightPanel(
                        highCount: _priorityCount(MaintenancePriority.high),
                        mediumCount: _priorityCount(MaintenancePriority.medium),
                        lowCount: _priorityCount(MaintenancePriority.low),
                        closedOrders: closedOrders,
                      ),
                    ),
                  ],
                );
              }

              return Column(
                children: [
                  _NotificationPanel(items: openNotifications),
                  const SizedBox(height: 12),
                  _WorkOrderPanel(items: openWorkOrders),
                  const SizedBox(height: 12),
                  _SideInsightPanel(
                    highCount: _priorityCount(MaintenancePriority.high),
                    mediumCount: _priorityCount(MaintenancePriority.medium),
                    lowCount: _priorityCount(MaintenancePriority.low),
                    closedOrders: closedOrders,
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  String _buildClosureRate() {
    final total = notifications.length + workOrders.length;
    if (total == 0) {
      return '0';
    }
    final closed = notifications.where((item) => !item.isOpen).length +
        workOrders.where((item) => !item.isOpen).length;
    return ((closed / total) * 100).toStringAsFixed(1);
  }

  int _priorityCount(MaintenancePriority priority) {
    final notificationCount =
        notifications.where((item) => item.priority == priority).length;
    final workOrderCount = workOrders.where((item) => item.priority == priority).length;
    return notificationCount + workOrderCount;
  }
}

class _HeroDashboardCard extends StatelessWidget {
  const _HeroDashboardCard({
    required this.openNotifications,
    required this.openWorkOrders,
    required this.closureRate,
  });

  final int openNotifications;
  final int openWorkOrders;
  final String closureRate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF162C47), Color(0xFF315F95)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2F48).withOpacity(0.2),
            blurRadius: 28,
            spreadRadius: -11,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Facilities Command Center',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Live operations overview for notifications, tasks, and resolution speed.',
            style: TextStyle(color: Colors.white.withOpacity(0.86), height: 1.3),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _HeroMetric(label: 'Open Notifications', value: '$openNotifications'),
              _HeroMetric(label: 'Open Work Orders', value: '$openWorkOrders'),
              _HeroMetric(label: 'Resolution Rate', value: '$closureRate%'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 206,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: Colors.white.withOpacity(0.84), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NotificationPanel extends StatelessWidget {
  const _NotificationPanel({required this.items});

  final List<NotificationRecord> items;

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      lift: 3,
      scale: 1.003,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Active Notifications', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Issues requiring immediate triage and investigation.',
                  style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const _EmptyCard(message: 'No active notifications right now.')
              else
                ...items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return DelayedSlideFade(
                    delay: Duration(milliseconds: 55 * index),
                    child: _DashboardTile(
                      icon: Icons.notification_important_outlined,
                      title: item.description,
                      subtitle: '${item.id}  |  ${item.location}',
                      status: item.status.label,
                      date: formatDate(item.date),
                      priority: item.priority,
                      onTap: () => Navigator.of(context).push(
                        _buildRoute(NotificationDetailPage(notification: item)),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkOrderPanel extends StatelessWidget {
  const _WorkOrderPanel({required this.items});

  final List<WorkOrderRecord> items;

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      lift: 3,
      scale: 1.003,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('In-Progress Work Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Execution queue for maintenance teams.', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const _EmptyCard(message: 'No open work orders right now.')
              else
                ...items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return DelayedSlideFade(
                    delay: Duration(milliseconds: 55 * index),
                    child: _DashboardTile(
                      icon: Icons.assignment_rounded,
                      title: item.description,
                      subtitle: '${item.id}  |  ${item.assignedTo}',
                      status: item.status.label,
                      date: formatDate(item.assignedDate),
                      priority: item.priority,
                      onTap: () => Navigator.of(context).push(
                        _buildRoute(WorkOrderDetailPage(workOrder: item)),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideInsightPanel extends StatelessWidget {
  const _SideInsightPanel({
    required this.highCount,
    required this.mediumCount,
    required this.lowCount,
    required this.closedOrders,
  });

  final int highCount;
  final int mediumCount;
  final int lowCount;
  final int closedOrders;

  @override
  Widget build(BuildContext context) {
    final total = math.max(1, highCount + mediumCount + lowCount);

    return HoverLift(
      lift: 3,
      scale: 1.003,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Priority Snapshot', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Distribution of current workload.', style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 12),
              _PriorityIndicator(
                label: 'High',
                color: const Color(0xFFC54848),
                value: highCount,
                ratio: highCount / total,
              ),
              const SizedBox(height: 8),
              _PriorityIndicator(
                label: 'Medium',
                color: const Color(0xFFD89026),
                value: mediumCount,
                ratio: mediumCount / total,
              ),
              const SizedBox(height: 8),
              _PriorityIndicator(
                label: 'Low',
                color: const Color(0xFF2C8C67),
                value: lowCount,
                ratio: lowCount / total,
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5FB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Completed Work Orders', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      '$closedOrders closed',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.date,
    required this.priority,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String status;
  final String date;
  final MaintenancePriority priority;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      lift: 2.4,
      scale: 1.002,
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDCE5F0)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF2FC),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, size: 18, color: const Color(0xFF285B9F)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.open_in_new_rounded, size: 18, color: Color(0xFF5A6C84)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Badge(
                        text: priority.label,
                        background: priority.softColor,
                        foreground: priority.color,
                      ),
                      _Badge(
                        text: status,
                        background:
                            status == 'Open' ? const Color(0xFFE7F7EE) : const Color(0xFFE9F1FC),
                        foreground:
                            status == 'Open' ? const Color(0xFF267A57) : const Color(0xFF2A5F99),
                      ),
                      _Badge(
                        text: date,
                        background: const Color(0xFFF2F5FA),
                        foreground: const Color(0xFF51617A),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(color: foreground, fontWeight: FontWeight.w700, fontSize: 11.5),
      ),
    );
  }
}

class _PriorityIndicator extends StatelessWidget {
  const _PriorityIndicator({
    required this.label,
    required this.color,
    required this.value,
    required this.ratio,
  });

  final String label;
  final Color color;
  final int value;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 5),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: ratio),
          duration: const Duration(milliseconds: 780),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: color.withOpacity(0.18),
                color: color,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message, style: TextStyle(color: Colors.grey.shade700)),
    );
  }
}

PageRouteBuilder<void> _buildRoute(Widget page) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, animation, __) => FadeTransition(opacity: animation, child: page),
    transitionsBuilder: (_, animation, __, child) {
      final slide = Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );
      return SlideTransition(position: slide, child: child);
    },
  );
}
