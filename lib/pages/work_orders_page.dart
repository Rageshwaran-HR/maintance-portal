import 'package:flutter/material.dart';

import '../models/maintenance_models.dart';
import '../utils/date_utils.dart';
import 'work_order_detail_page.dart';

enum WorkOrderFilter { all, open, closed }

class WorkOrdersPage extends StatefulWidget {
  const WorkOrdersPage({
    super.key,
    required this.workOrders,
  });

  final List<WorkOrderRecord> workOrders;

  @override
  State<WorkOrdersPage> createState() => _WorkOrdersPageState();
}

class _WorkOrdersPageState extends State<WorkOrdersPage> {
  WorkOrderFilter _filter = WorkOrderFilter.all;

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _filteredOrders();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Work Order Control Center',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Prioritize, dispatch, and track field execution progress.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SummaryChip(
                      label: 'Total',
                      value: widget.workOrders.length,
                      color: const Color(0xFF607385),
                    ),
                    _SummaryChip(
                      label: 'Open',
                      value: widget.workOrders.where((item) => item.isOpen).length,
                      color: const Color(0xFF2C8C67),
                    ),
                    _SummaryChip(
                      label: 'Closed',
                      value: widget.workOrders.where((item) => !item.isOpen).length,
                      color: const Color(0xFF315F95),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SegmentedButton<WorkOrderFilter>(
                  selected: {_filter},
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: WorkOrderFilter.all, label: Text('All')),
                    ButtonSegment(value: WorkOrderFilter.open, label: Text('Open')),
                    ButtonSegment(value: WorkOrderFilter.closed, label: Text('Closed')),
                  ],
                  onSelectionChanged: (selection) {
                    setState(() => _filter = selection.first);
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...filteredOrders.map(
          (workOrder) => _WorkOrderTile(
            workOrder: workOrder,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => WorkOrderDetailPage(workOrder: workOrder),
              ),
            ),
          ),
        ),
        if (filteredOrders.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                'No work orders match this filter.',
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ),
          ),
      ],
    );
  }

  List<WorkOrderRecord> _filteredOrders() {
    final list = <WorkOrderRecord>[];

    for (final workOrder in widget.workOrders) {
      if (_filter == WorkOrderFilter.open && !workOrder.isOpen) {
        continue;
      }
      if (_filter == WorkOrderFilter.closed && workOrder.isOpen) {
        continue;
      }
      list.add(workOrder);
    }

    list.sort((a, b) => b.assignedDate.compareTo(a.assignedDate));
    return list;
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(color: color, fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _WorkOrderTile extends StatelessWidget {
  const _WorkOrderTile({required this.workOrder, required this.onTap});

  final WorkOrderRecord workOrder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final priority = workOrder.priority;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.assignment_rounded, color: Color(0xFF285B9F)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workOrder.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Order ${workOrder.id}  |  ${workOrder.assignedTo}',
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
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
                      text: workOrder.status.label,
                      background: workOrder.isOpen
                          ? const Color(0xFFE7F7EE)
                          : const Color(0xFFE9F1FC),
                      foreground:
                          workOrder.isOpen ? const Color(0xFF267A57) : const Color(0xFF2A5F99),
                    ),
                    _Badge(
                      text: 'Assigned ${formatDate(workOrder.assignedDate)}',
                      background: const Color(0xFFF2F5FA),
                      foreground: const Color(0xFF51617A),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 16, color: Color(0xFF5A6C84)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        workOrder.location,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFF5A6C84)),
                  ],
                ),
              ],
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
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