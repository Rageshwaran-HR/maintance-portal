import 'package:flutter/material.dart';

enum MaintenancePriority { high, medium, low }

extension MaintenancePriorityX on MaintenancePriority {
  String get label {
    switch (this) {
      case MaintenancePriority.high:
        return 'High';
      case MaintenancePriority.medium:
        return 'Medium';
      case MaintenancePriority.low:
        return 'Low';
    }
  }

  Color get color {
    switch (this) {
      case MaintenancePriority.high:
        return const Color(0xFFD24444);
      case MaintenancePriority.medium:
        return const Color(0xFFDC9A2A);
      case MaintenancePriority.low:
        return const Color(0xFF36996D);
    }
  }

  Color get softColor => color.withOpacity(0.14);
}

enum RecordStatus { open, closed }

extension RecordStatusX on RecordStatus {
  String get label {
    switch (this) {
      case RecordStatus.open:
        return 'Open';
      case RecordStatus.closed:
        return 'Closed';
    }
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.timestamp,
    required this.title,
    required this.description,
    required this.actor,
  });

  final DateTime timestamp;
  final String title;
  final String description;
  final String actor;
}

class NotificationRecord {
  const NotificationRecord({
    required this.id,
    required this.description,
    required this.priority,
    required this.status,
    required this.date,
    required this.location,
    required this.history,
  });

  final String id;
  final String description;
  final MaintenancePriority priority;
  final RecordStatus status;
  final DateTime date;
  final String location;
  final List<HistoryEntry> history;

  bool get isOpen => status == RecordStatus.open;
}

class WorkOrderRecord {
  const WorkOrderRecord({
    required this.id,
    required this.description,
    required this.priority,
    required this.status,
    required this.assignedDate,
    required this.assignedTo,
    required this.location,
    required this.history,
  });

  final String id;
  final String description;
  final MaintenancePriority priority;
  final RecordStatus status;
  final DateTime assignedDate;
  final String assignedTo;
  final String location;
  final List<HistoryEntry> history;

  bool get isOpen => status == RecordStatus.open;
}
