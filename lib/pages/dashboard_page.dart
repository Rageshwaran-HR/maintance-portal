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
  bool _showOpenNotifications = true;
  bool _showOpenWorkOrders = true;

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
      site: 'Tower B / Utility Plant',
      assignedTo: 'Ops Queue',
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 21, 8, 30),
          title: 'Alert received',
          description: 'IoT monitor triggered low-fuel alarm.',
          actor: 'System',
        ),
        HistoryEvent(
          timestamp: DateTime(2026, 4, 21, 8, 45),
          title: 'Supervisor notified',
          description: 'Operations supervisor acknowledged alert.',
          actor: 'A. Patel',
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
      site: 'Tower A / Level 1',
      assignedTo: 'Maintenance West',
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 20, 9, 20),
          title: 'Warning created',
          description: 'Building sensor raised anomaly event.',
          actor: 'System',
        ),
        HistoryEvent(
          timestamp: DateTime(2026, 4, 20, 10, 10),
          title: 'Technician dispatched',
          description: 'Field technician assigned for inspection.',
          actor: 'Dispatch',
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
      site: 'North Garage',
      assignedTo: 'Network Team',
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 17, 12, 10),
          title: 'Issue detected',
          description: 'Gate node stopped reporting heartbeat packets.',
          actor: 'System',
        ),
        HistoryEvent(
          timestamp: DateTime(2026, 4, 17, 13, 30),
          title: 'Issue resolved',
          description: 'Connectivity restored and service validated.',
          actor: 'D. Wills',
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
      site: 'Tower B / Roof',
      requester: 'Facilities Control',
      dueDate: DateTime(2026, 4, 24),
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 22, 7, 5),
          title: 'Work order created',
          description: 'Generated from incident escalation policy.',
          actor: 'System',
        ),
        HistoryEvent(
          timestamp: DateTime(2026, 4, 22, 8, 0),
          title: 'Parts requested',
          description: 'Condenser fan assembly requested from stock.',
          actor: 'M. Chen',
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
      site: 'Basement / Fire Systems',
      requester: 'Security Desk',
      dueDate: DateTime(2026, 4, 25),
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 19, 11, 20),
          title: 'Inspection request added',
          description: 'Security team logged moisture near manifold.',
          actor: 'E. Gomez',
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
      site: 'Loading Dock',
      requester: 'Logistics Lead',
      history: [
        HistoryEvent(
          timestamp: DateTime(2026, 4, 14, 15, 0),
          title: 'Task closed',
          description: 'Site manager approved completion report.',
          actor: 'J. Reyes',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final notificationOpenCount = _notifications.where((n) => n.isOpen).length;
    final workOrderOpenCount = _workOrders.where((w) => w.isOpen).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            pinned: true,
            backgroundColor: const Color(0xFF1B2A41),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(start: 20, bottom: 16),
              title: const Text('Operations Dashboard'),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B2A41), Color(0xFF324A6D)],
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 56),
                    child: Row(
                      children: [
                        Expanded(
                          child: _KpiBadge(
                            label: 'Open Notifications',
                            value: '$notificationOpenCount',
                            icon: Icons.notifications_none,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _KpiBadge(
                            label: 'Open Work Orders',
                            value: '$workOrderOpenCount',
                            icon: Icons.assignment_outlined,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            sliver: SliverList.list(
              children: [
                _AdvancedModule(
                  title: 'Notifications',
                  subtitle: 'Realtime events and exception alerts',
                  icon: Icons.campaign_outlined,
                  showOpen: _showOpenNotifications,
                  onSegmentChanged: (open) => setState(() => _showOpenNotifications = open),
                  items: _notifications,
                  itemBuilder: (notification) => _AdvancedCard(
                    heroTag: 'notification-${notification.id}',
                    icon: notification.icon,
                    title: notification.title,
                    summary: notification.summary,
                    status: notification.status,
                    priority: notification.priority,
                    metadata: [
                      'ID ${notification.id}',
                      notification.site,
                      _formatDate(notification.createdAt),
                    ],
                    onTap: () => _pushWithAnimation(
                      context,
                      NotificationDetailPage(notification: notification),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                _AdvancedModule(
                  title: 'Work Orders',
                  subtitle: 'Execution-ready maintenance tasks',
                  icon: Icons.build_circle_outlined,
                  showOpen: _showOpenWorkOrders,
                  onSegmentChanged: (open) => setState(() => _showOpenWorkOrders = open),
                  items: _workOrders,
                  itemBuilder: (order) => _AdvancedCard(
                    heroTag: 'workorder-${order.id}',
                    icon: order.icon,
                    title: order.title,
                    summary: order.summary,
                    status: order.status,
                    priority: order.priority,
                    metadata: [
                      'ID ${order.id}',
                      order.site,
                      if (order.dueDate != null) 'Due ${_formatDate(order.dueDate!)}',
                    ],
                    onTap: () => _pushWithAnimation(
                      context,
                      WorkOrderDetailPage(workOrder: order),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  void _pushWithAnimation(BuildContext context, Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, animation, __) => FadeTransition(opacity: animation, child: page),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.045),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          );
        },
      ),
    );
  }
}

class _AdvancedModule<T> extends StatelessWidget {
  const _AdvancedModule({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.showOpen,
    required this.onSegmentChanged,
    required this.items,
    required this.itemBuilder,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool showOpen;
  final ValueChanged<bool> onSegmentChanged;
  final List<T> items;
  final Widget Function(T) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final filtered = items.where((item) {
      final open = switch (item) {
        NotificationItem notification => notification.isOpen,
        WorkOrderItem workOrder => workOrder.isOpen,
        _ => true,
      };
      return showOpen == open;
    }).toList();

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            spreadRadius: -8,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFF4C6A93).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: const Color(0xFF314A69)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                segments: const [
                  ButtonSegment(value: true, label: Text('Open')),
                  ButtonSegment(value: false, label: Text('Closed')),
                ],
                selected: {showOpen},
                onSelectionChanged: (selected) => onSegmentChanged(selected.first),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            child: filtered.isEmpty
                ? Container(
                    key: ValueKey('empty-$title-$showOpen'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFD),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      showOpen ? 'No open items in $title.' : 'No closed items in $title.',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  )
                : Column(
                    key: ValueKey('list-$title-$showOpen'),
                    children: filtered.map(itemBuilder).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AdvancedCard extends StatefulWidget {
  const _AdvancedCard({
    required this.heroTag,
    required this.icon,
    required this.title,
    required this.summary,
    required this.status,
    required this.priority,
    required this.metadata,
    required this.onTap,
  });

  final String heroTag;
  final IconData icon;
  final String title;
  final String summary;
  final String status;
  final PriorityLevel priority;
  final List<String> metadata;
  final VoidCallback onTap;

  @override
  State<_AdvancedCard> createState() => _AdvancedCardState();
}

class _AdvancedCardState extends State<_AdvancedCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: widget.heroTag,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        transform: Matrix4.identity()..scale(_pressed ? 0.985 : 1),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDBE3F0)),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFDFEFF)],
          ),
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
                      Icon(widget.icon, size: 21, color: const Color(0xFF3B516F)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      _PriorityChip(priority: widget.priority),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(widget.summary, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: widget.metadata
                        .map(
                          (meta) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2F5FA),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              meta,
                              style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5B71)),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 14, color: Colors.grey.shade600),
                      const SizedBox(width: 6),
                      Text(
                        widget.status,
                        style: TextStyle(
                          color: Colors.grey.shade800,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right, size: 18, color: Color(0xFF7389A8)),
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

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});

  final PriorityLevel priority;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: priority.softBackground,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        priority.label,
        style: TextStyle(
          color: priority.color,
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
        ),
      ),
    );
  }
}

class _KpiBadge extends StatelessWidget {
  const _KpiBadge({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
