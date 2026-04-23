import 'package:flutter/material.dart';

import 'dashboard_models.dart';

class WorkOrderDetailPage extends StatelessWidget {
  const WorkOrderDetailPage({super.key, required this.workOrder});

  final WorkOrderItem workOrder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      appBar: AppBar(
        title: Text('Work Order ${workOrder.id}'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth > 640 ? 28.0 : 16.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(horizontalPadding, 4, horizontalPadding, 20),
            children: [
              Hero(
                tag: 'workorder-${workOrder.id}',
                child: Material(
                  color: Colors.transparent,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFFFFFF), Color(0xFFF8FCFA)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2F6F57).withValues(alpha: 0.12),
                          blurRadius: 24,
                          spreadRadius: -8,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF7EF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(workOrder.icon, color: const Color(0xFF2D6A4F)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                workOrder.title,
                                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
                              ),
                            ),
                            _PriorityChip(priority: workOrder.priority),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          workOrder.summary,
                          style: TextStyle(color: Colors.grey.shade700, height: 1.35),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: [
                            _MetaPill(label: 'ID', value: workOrder.id),
                            _MetaPill(label: 'Site', value: workOrder.site),
                            _MetaPill(label: 'Status', value: workOrder.status),
                            _MetaPill(label: 'Created', value: _formatDate(workOrder.createdAt)),
                            _MetaPill(label: 'Requester', value: workOrder.requester),
                            if (workOrder.dueDate != null)
                              _MetaPill(label: 'Due', value: _formatDate(workOrder.dueDate!)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _HistoryPanel(events: workOrder.history),
            ],
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel({required this.events});

  final List<HistoryEvent> events;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            spreadRadius: -8,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Execution History', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          ...events.asMap().entries.map(
            (entry) => _TimelineItem(event: entry.value, isLast: entry.key == events.length - 1),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.event, required this.isLast});

  final HistoryEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(color: Color(0xFF2D6A4F), shape: BoxShape.circle),
            ),
            if (!isLast)
              Container(width: 2, height: 48, color: const Color(0xFFAED7C3).withValues(alpha: 0.9)),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  '${_formatDateTime(event.timestamp)}${event.actor == null ? '' : ' • ${event.actor}'}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(event.description, style: TextStyle(color: Colors.grey.shade800)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});

  final PriorityLevel priority;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: priority.softBackground, borderRadius: BorderRadius.circular(100)),
      child: Text(
        priority.label,
        style: TextStyle(color: priority.color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF6F1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Color(0xFF3F5B4D), fontSize: 11.5),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
