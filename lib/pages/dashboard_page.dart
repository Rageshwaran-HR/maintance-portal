import 'package:flutter/material.dart';

import 'dashboard_models.dart';
import 'notification_detail_page.dart';
import 'work_order_detail_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final List<NotificationItem> _notifications = const [
    NotificationItem(
      id: 'NTF-2031',
      title: 'Generator fuel alert',
      status: 'Awaiting Assignment',
      priority: PriorityLevel.high,
      createdAt: DateTime(2026, 4, 21),
      summary: 'Fuel reserves dropped under the 20% threshold.',
      icon: Icons.notifications_active_outlined,
      isOpen: true,
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 21, 8, 30),
          title: 'Alert received',
          description: 'IoT monitor triggered low-fuel alarm.',
        ),
        HistoryEvent(
          timestamp: DateTime(2026, 4, 21, 8, 45),
          title: 'Supervisor notified',
          description: 'Operations supervisor acknowledged alert.',
        ),
      ],
    ),
    NotificationItem(
      id: 'NTF-2017',
      title: 'Lobby HVAC vibration warning',
      status: 'Investigating',
      priority: PriorityLevel.medium,
      createdAt: DateTime(2026, 4, 20),
      summary: 'Sensor reports vibration above baseline for 18 minutes.',
      icon: Icons.waves_outlined,
      isOpen: true,
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 20, 9, 20),
          title: 'Warning created',
          description: 'Building sensor raised anomaly event.',
        ),
        HistoryEvent(
          timestamp: DateTime(2026, 4, 20, 10, 10),
          title: 'Technician dispatched',
          description: 'Field technician assigned for inspection.',
        ),
      ],
    ),
    NotificationItem(
      id: 'NTF-1965',
      title: 'Parking gate communication restored',
      status: 'Resolved',
      priority: PriorityLevel.low,
      createdAt: DateTime(2026, 4, 17),
      summary: 'Intermittent outage resolved after network reboot.',
      icon: Icons.router_outlined,
      isOpen: false,
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 17, 12, 10),
          title: 'Issue detected',
          description: 'Gate node stopped reporting heartbeat packets.',
        ),
        HistoryEvent(
          timestamp: DateTime(2026, 4, 17, 13, 30),
          title: 'Issue resolved',
          description: 'Connectivity restored and service validated.',
        ),
      ],
    ),
  ];

  final List<WorkOrderItem> _workOrders = const [
    WorkOrderItem(
      id: 'WO-8843',
      title: 'Replace rooftop condenser fan',
      status: 'In Progress',
      priority: PriorityLevel.high,
      createdAt: DateTime(2026, 4, 22),
      summary: 'Critical cooling asset is offline for Tower B.',
      icon: Icons.construction_outlined,
      isOpen: true,
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 22, 7, 5),
          title: 'Work order created',
          description: 'Generated from incident escalation policy.',
        ),
        HistoryEvent(
          timestamp: DateTime(2026, 4, 22, 8, 0),
          title: 'Parts requested',
          description: 'Condenser fan assembly requested from stock.',
        ),
      ],
    ),
    WorkOrderItem(
      id: 'WO-8791',
      title: 'Inspect fire pump room leak',
      status: 'Pending Approval',
      priority: PriorityLevel.medium,
      createdAt: DateTime(2026, 4, 19),
      summary: 'Minor leak detected near valve bank #3.',
      icon: Icons.plumbing_outlined,
      isOpen: true,
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 19, 11, 20),
          title: 'Inspection request added',
          description: 'Security team logged moisture near manifold.',
        ),
      ],
    ),
    WorkOrderItem(
      id: 'WO-8612',
      title: 'Loading dock lighting replacement',
      status: 'Closed',
      priority: PriorityLevel.low,
      createdAt: DateTime(2026, 4, 14),
      summary: 'Completed replacement of 8 defective fixtures.',
      icon: Icons.lightbulb_outline,
      isOpen: false,
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 14, 15, 0),
          title: 'Task closed',
          description: 'Site manager approved completion report.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: theme.colorScheme.onSurface,
        title: const Text('Operations Dashboard'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        children: [
          _DashboardModule<NotificationItem>(
            title: 'Notifications',
            subtitle: 'System and field updates',
            icon: Icons.notifications_none,
            openItems: _notifications.where((item) => item.isOpen).toList(),
            closedItems: _notifications.where((item) => !item.isOpen).toList(),
            itemBuilder: (item) => _EnterpriseCard(
              heroTag: 'notification-${item.id}',
              icon: item.icon,
              title: item.title,
              id: item.id,
              status: item.status,
              createdAt: item.createdAt,
              priority: item.priority,
              summary: item.summary,
              onTap: () => _openWithTransition(
                context,
                NotificationDetailPage(notification: item),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _DashboardModule<WorkOrderItem>(
            title: 'Work Orders',
            subtitle: 'Maintenance execution queue',
            icon: Icons.assignment_outlined,
            openItems: _workOrders.where((item) => item.isOpen).toList(),
            closedItems: _workOrders.where((item) => !item.isOpen).toList(),
            itemBuilder: (item) => _EnterpriseCard(
              heroTag: 'workorder-${item.id}',
              icon: item.icon,
              title: item.title,
              id: item.id,
              status: item.status,
              createdAt: item.createdAt,
              priority: item.priority,
              summary: item.summary,
              onTap: () => _openWithTransition(
                context,
                WorkOrderDetailPage(workOrder: item),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openWithTransition(BuildContext context, Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: page,
        ),
        transitionsBuilder: (_, animation, __, child) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));

          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }
}

class _DashboardModule<T> extends StatelessWidget {
  const _DashboardModule({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.openItems,
    required this.closedItems,
    required this.itemBuilder,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<T> openItems;
  final List<T> closedItems;
  final Widget Function(T item) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blueGrey.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 20, color: Colors.blueGrey.shade700),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SegmentedSection<T>(label: 'Open', items: openItems, itemBuilder: itemBuilder),
        const SizedBox(height: 14),
        _SegmentedSection<T>(
          label: 'Closed',
          items: closedItems,
          itemBuilder: itemBuilder,
          emptyMessage: 'No closed items.',
        ),
      ],
    );
  }
}

class _SegmentedSection<T> extends StatelessWidget {
  const _SegmentedSection({
    required this.label,
    required this.items,
    required this.itemBuilder,
    this.emptyMessage = 'No items found.',
  });

  final String label;
  final List<T> items;
  final Widget Function(T item) itemBuilder;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(emptyMessage),
          )
        else
          ...items.map(itemBuilder),
      ],
    );
  }
}

class _EnterpriseCard extends StatefulWidget {
  const _EnterpriseCard({
    required this.heroTag,
    required this.icon,
    required this.title,
    required this.id,
    required this.status,
    required this.createdAt,
    required this.priority,
    required this.summary,
    required this.onTap,
  });

  final String heroTag;
  final IconData icon;
  final String title;
  final String id;
  final String status;
  final DateTime createdAt;
  final PriorityLevel priority;
  final String summary;
  final VoidCallback onTap;

  @override
  State<_EnterpriseCard> createState() => _EnterpriseCardState();
}

class _EnterpriseCardState extends State<_EnterpriseCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: widget.heroTag,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        transform: Matrix4.identity()..scale(_pressed ? 0.98 : 1.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: _pressed ? 10 : 18,
              spreadRadius: -4,
              color: Colors.black.withValues(alpha: 0.10),
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onHighlightChanged: (value) => setState(() => _pressed = value),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(widget.icon, color: Colors.blueGrey.shade700),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      _PriorityChip(priority: widget.priority),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.summary,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _MetaText(label: 'ID', value: widget.id),
                      _MetaText(
                        label: 'Date',
                        value:
                            '${widget.createdAt.year}-${widget.createdAt.month.toString().padLeft(2, '0')}-${widget.createdAt.day.toString().padLeft(2, '0')}',
                      ),
                      _MetaText(label: 'Status', value: widget.status),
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

class _MetaText extends StatelessWidget {
  const _MetaText({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        children: [
          TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          TextSpan(text: value),
        ],
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});

  final PriorityLevel priority;

  @override
  Widget build(BuildContext context) {
    final color = priority.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: color.withValues(alpha: 0.14),
      ),
      child: Text(
        priority.label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      ),
    );
  }
}
