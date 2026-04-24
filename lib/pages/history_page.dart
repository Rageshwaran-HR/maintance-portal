import 'package:flutter/material.dart';

import '../models/maintenance_models.dart';
import '../utils/date_utils.dart';
import 'notification_detail_page.dart';
import 'work_order_detail_page.dart';

enum HistoryFilter { all, notifications, workOrders }

class HistoryPage extends StatefulWidget {
  const HistoryPage({
    super.key,
    required this.notifications,
    required this.workOrders,
  });

  final List<NotificationRecord> notifications;
  final List<WorkOrderRecord> workOrders;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  HistoryFilter _filter = HistoryFilter.all;

  @override
  Widget build(BuildContext context) {
    final entries = _buildEntries();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE3EAF1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Activity History',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                'Audit trail across all notifications and work orders.',
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 14),
              SegmentedButton<HistoryFilter>(
                selected: {_filter},
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: HistoryFilter.all, label: Text('All')),
                  ButtonSegment(value: HistoryFilter.notifications, label: Text('Notifications')),
                  ButtonSegment(value: HistoryFilter.workOrders, label: Text('Work Orders')),
                ],
                onSelectionChanged: (values) {
                  setState(() => _filter = values.first);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (entries.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE3EAF1)),
            ),
            child: const Text('No history records available for this filter.'),
          )
        else
          ...entries.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return _HistoryTile(
              item: item,
              delay: Duration(milliseconds: index * 35),
              onTap: () {
                if (item.notification != null) {
                  Navigator.of(context).push(
                    _buildRoute(NotificationDetailPage(notification: item.notification!)),
                  );
                }
                if (item.workOrder != null) {
                  Navigator.of(context).push(
                    _buildRoute(WorkOrderDetailPage(workOrder: item.workOrder!)),
                  );
                }
              },
            );
          }),
      ],
    );
  }

  List<_HistoryFeedItem> _buildEntries() {
    final output = <_HistoryFeedItem>[];

    if (_filter == HistoryFilter.all || _filter == HistoryFilter.notifications) {
      for (final notification in widget.notifications) {
        for (final event in notification.history) {
          output.add(
            _HistoryFeedItem(
              categoryLabel: 'Notification',
              sourceId: notification.id,
              sourceDescription: notification.description,
              sourceStatus: notification.status.label,
              priority: notification.priority,
              event: event,
              notification: notification,
            ),
          );
        }
      }
    }

    if (_filter == HistoryFilter.all || _filter == HistoryFilter.workOrders) {
      for (final workOrder in widget.workOrders) {
        for (final event in workOrder.history) {
          output.add(
            _HistoryFeedItem(
              categoryLabel: 'Work Order',
              sourceId: workOrder.id,
              sourceDescription: workOrder.description,
              sourceStatus: workOrder.status.label,
              priority: workOrder.priority,
              event: event,
              workOrder: workOrder,
            ),
          );
        }
      }
    }

    output.sort((a, b) => b.event.timestamp.compareTo(a.event.timestamp));
    return output;
  }
}

PageRouteBuilder<void> _buildRoute(Widget page) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, animation, __) => FadeTransition(opacity: animation, child: page),
    transitionsBuilder: (_, animation, __, child) {
      final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(curve),
        child: child,
      );
    },
  );
}

class _HistoryTile extends StatefulWidget {
  const _HistoryTile({
    required this.item,
    required this.delay,
    required this.onTap,
  });

  final _HistoryFeedItem item;
  final Duration delay;
  final VoidCallback onTap;

  @override
  State<_HistoryTile> createState() => _HistoryTileState();
}

class _HistoryTileState extends State<_HistoryTile> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.delay, () {
      if (!mounted) {
        return;
      }
      setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return AnimatedSlide(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      offset: _visible ? Offset.zero : const Offset(0, 0.03),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: _visible ? 1 : 0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE3EAF1)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F4F9),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.categoryLabel,
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: item.priority.softColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.priority.label,
                            style: TextStyle(
                              color: item.priority.color,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          formatDate(item.event.timestamp),
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${item.sourceId} - ${item.event.title}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.sourceDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700, height: 1.3),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.event.description,
                      style: const TextStyle(height: 1.3),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${item.sourceStatus} - ${item.event.actor}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.open_in_new_rounded, size: 17, color: Color(0xFF607587)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryFeedItem {
  const _HistoryFeedItem({
    required this.categoryLabel,
    required this.sourceId,
    required this.sourceDescription,
    required this.sourceStatus,
    required this.priority,
    required this.event,
    this.notification,
    this.workOrder,
  });

  final String categoryLabel;
  final String sourceId;
  final String sourceDescription;
  final String sourceStatus;
  final MaintenancePriority priority;
  final HistoryEntry event;
  final NotificationRecord? notification;
  final WorkOrderRecord? workOrder;
}
