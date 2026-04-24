import 'package:flutter/material.dart';

import '../models/maintenance_models.dart';

class TeamPage extends StatelessWidget {
  const TeamPage({
    super.key,
    required this.workOrders,
    required this.notifications,
  });

  final List<WorkOrderRecord> workOrders;
  final List<NotificationRecord> notifications;

  @override
  Widget build(BuildContext context) {
    final teams = _buildTeamMetrics();
    final openTasks = notifications.where((item) => item.isOpen).length +
        workOrders.where((item) => item.isOpen).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xFF173D36), Color(0xFF2C7264)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3F3A).withOpacity(0.18),
                blurRadius: 26,
                spreadRadius: -10,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Team Operations',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Crew workload balance, shifts, and execution readiness.',
                style: TextStyle(color: Colors.white.withOpacity(0.86)),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  _HeroPill(label: 'Total Teams', value: '${teams.length}'),
                  _HeroPill(label: 'Open Tasks', value: '$openTasks'),
                  _HeroPill(
                    label: 'Avg Load',
                    value: '${_avgLoad(teams).toStringAsFixed(1)}',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...teams.map((team) => _TeamCard(team: team)),
        const SizedBox(height: 6),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Shift Coverage', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                _ShiftRow(label: 'Morning (06:00-14:00)', coverage: 0.92),
                SizedBox(height: 10),
                _ShiftRow(label: 'Evening (14:00-22:00)', coverage: 0.86),
                SizedBox(height: 10),
                _ShiftRow(label: 'Night (22:00-06:00)', coverage: 0.74),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<_TeamMetric> _buildTeamMetrics() {
    final metrics = <String, _TeamMetric>{};

    for (final order in workOrders) {
      final current = metrics[order.assignedTo] ??
          _TeamMetric(name: order.assignedTo, totalOrders: 0, openOrders: 0, highPriority: 0);

      metrics[order.assignedTo] = current.copyWith(
        totalOrders: current.totalOrders + 1,
        openOrders: current.openOrders + (order.isOpen ? 1 : 0),
        highPriority:
            current.highPriority + (order.priority == MaintenancePriority.high ? 1 : 0),
      );
    }

    final list = metrics.values.toList();
    list.sort((a, b) => b.openOrders.compareTo(a.openOrders));
    return list;
  }

  double _avgLoad(List<_TeamMetric> teams) {
    if (teams.isEmpty) {
      return 0;
    }

    final totalOpen = teams.fold<int>(0, (sum, team) => sum + team.openOrders);
    return totalOpen / teams.length;
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({required this.team});

  final _TeamMetric team;

  @override
  Widget build(BuildContext context) {
    final loadRatio =
      team.totalOrders == 0 ? 0.0 : (team.openOrders / team.totalOrders).clamp(0.0, 1.0).toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F4F1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.groups_rounded, color: Color(0xFF1E6B5B)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      team.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F2FF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${team.openOrders} open',
                      style: const TextStyle(
                        color: Color(0xFF2A5F99),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'High-priority queue: ${team.highPriority}',
                style: TextStyle(color: Colors.grey.shade700),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: loadRatio,
                  minHeight: 9,
                  color: const Color(0xFF1E6B5B),
                  backgroundColor: const Color(0xFFD8ECE7),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Load ${team.openOrders}/${team.totalOrders}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withOpacity(0.14),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ShiftRow extends StatelessWidget {
  const _ShiftRow({required this.label, required this.coverage});

  final String label;
  final double coverage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('${(coverage * 100).toStringAsFixed(0)}%'),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: coverage,
            minHeight: 8,
            backgroundColor: const Color(0xFFE5EBF2),
            color: coverage >= 0.85
                ? const Color(0xFF2C8C67)
                : coverage >= 0.75
                    ? const Color(0xFFD89026)
                    : const Color(0xFFC54848),
          ),
        ),
      ],
    );
  }
}

class _TeamMetric {
  const _TeamMetric({
    required this.name,
    required this.totalOrders,
    required this.openOrders,
    required this.highPriority,
  });

  final String name;
  final int totalOrders;
  final int openOrders;
  final int highPriority;

  _TeamMetric copyWith({
    String? name,
    int? totalOrders,
    int? openOrders,
    int? highPriority,
  }) {
    return _TeamMetric(
      name: name ?? this.name,
      totalOrders: totalOrders ?? this.totalOrders,
      openOrders: openOrders ?? this.openOrders,
      highPriority: highPriority ?? this.highPriority,
    );
  }
}