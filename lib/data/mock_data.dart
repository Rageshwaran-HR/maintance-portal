import '../models/maintenance_models.dart';

class MockDataRepository {
  const MockDataRepository._();

  static final notifications = <NotificationRecord>[
    NotificationRecord(
      id: 'NTF-34021',
      description: 'Main chiller pressure exceeded configured threshold for 7 minutes.',
      priority: MaintenancePriority.high,
      status: RecordStatus.open,
      date: DateTime(2026, 4, 23),
      location: 'Tower A - Cooling Plant',
      history: [
        HistoryEntry(
          timestamp: DateTime(2026, 4, 23, 8, 42),
          title: 'Alert Generated',
          description: 'Sensor stream raised a critical pressure anomaly.',
          actor: 'Auto Monitor',
        ),
        HistoryEntry(
          timestamp: DateTime(2026, 4, 23, 8, 55),
          title: 'Ops Team Notified',
          description: 'Control room engineer acknowledged and escalated.',
          actor: 'R. Sharma',
        ),
      ],
    ),
    NotificationRecord(
      id: 'NTF-33984',
      description: 'Loading dock bay door motor reported irregular vibration profile.',
      priority: MaintenancePriority.medium,
      status: RecordStatus.open,
      date: DateTime(2026, 4, 22),
      location: 'South Dock - Bay 3',
      history: [
        HistoryEntry(
          timestamp: DateTime(2026, 4, 22, 14, 5),
          title: 'Warning Captured',
          description: 'Door cycle speed variation crossed tolerance.',
          actor: 'System',
        ),
        HistoryEntry(
          timestamp: DateTime(2026, 4, 22, 14, 30),
          title: 'Assigned For Review',
          description: 'Mechanical team queued this for inspection.',
          actor: 'Dispatch',
        ),
      ],
    ),
    NotificationRecord(
      id: 'NTF-33702',
      description: 'Emergency stairwell lights restored after breaker reset and testing.',
      priority: MaintenancePriority.low,
      status: RecordStatus.closed,
      date: DateTime(2026, 4, 19),
      location: 'Block C - Stairwell 2',
      history: [
        HistoryEntry(
          timestamp: DateTime(2026, 4, 19, 10, 2),
          title: 'Incident Logged',
          description: 'Security noted partial light outage on Level 3.',
          actor: 'Security Desk',
        ),
        HistoryEntry(
          timestamp: DateTime(2026, 4, 19, 11, 26),
          title: 'Closed',
          description: 'Electrical team replaced fuse and validated operation.',
          actor: 'L. Pereira',
        ),
      ],
    ),
  ];

  static final workOrders = <WorkOrderRecord>[
    WorkOrderRecord(
      id: 'WO-11872',
      description: 'Replace condenser fan assembly for HVAC Unit AX-12.',
      priority: MaintenancePriority.high,
      status: RecordStatus.open,
      assignedDate: DateTime(2026, 4, 23),
      assignedTo: 'Mechanical Team A',
      location: 'Tower A - Roof Deck',
      history: [
        HistoryEntry(
          timestamp: DateTime(2026, 4, 23, 9, 10),
          title: 'Work Order Raised',
          description: 'Generated from high-priority chiller notification.',
          actor: 'Maintenance Engine',
        ),
        HistoryEntry(
          timestamp: DateTime(2026, 4, 23, 9, 32),
          title: 'Team Assigned',
          description: 'Mechanical Team A accepted the assignment.',
          actor: 'Scheduler',
        ),
      ],
    ),
    WorkOrderRecord(
      id: 'WO-11839',
      description: 'Inspect and seal minor leak near fire line valve manifold.',
      priority: MaintenancePriority.medium,
      status: RecordStatus.open,
      assignedDate: DateTime(2026, 4, 21),
      assignedTo: 'Utilities Team',
      location: 'Basement - Fire Pump Room',
      history: [
        HistoryEntry(
          timestamp: DateTime(2026, 4, 21, 12, 40),
          title: 'Task Created',
          description: 'Preventive action requested by audit supervisor.',
          actor: 'J. Dsouza',
        ),
      ],
    ),
    WorkOrderRecord(
      id: 'WO-11711',
      description: 'Completed replacement of six damaged lobby downlights.',
      priority: MaintenancePriority.low,
      status: RecordStatus.closed,
      assignedDate: DateTime(2026, 4, 17),
      assignedTo: 'Electrical Team 2',
      location: 'Main Lobby',
      history: [
        HistoryEntry(
          timestamp: DateTime(2026, 4, 17, 15, 2),
          title: 'Execution Started',
          description: 'Fixture removal and wiring checks completed.',
          actor: 'Electrical Team 2',
        ),
        HistoryEntry(
          timestamp: DateTime(2026, 4, 17, 17, 18),
          title: 'Closed',
          description: 'Lighting lux levels confirmed and signed off.',
          actor: 'Facilities Manager',
        ),
      ],
    ),
  ];
}
