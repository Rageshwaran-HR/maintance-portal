import 'package:flutter/material.dart';

enum PriorityLevel { high, medium, low }

extension PriorityLevelX on PriorityLevel {
  String get label {
    switch (this) {
      case PriorityLevel.high:
        return 'High';
      case PriorityLevel.medium:
        return 'Medium';
      case PriorityLevel.low:
        return 'Low';
    }
  }

  Color get color {
    switch (this) {
      case PriorityLevel.high:
        return Colors.red.shade600;
      case PriorityLevel.medium:
        return Colors.amber.shade700;
      case PriorityLevel.low:
        return Colors.green.shade600;
    }
  }
}

class HistoryEvent {
  const HistoryEvent({
    required this.timestamp,
    required this.title,
    required this.description,
  });

  final DateTime timestamp;
  final String title;
  final String description;
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.summary,
    required this.history,
    required this.icon,
    required this.isOpen,
  });

  final String id;
  final String title;
  final String status;
  final PriorityLevel priority;
  final DateTime createdAt;
  final String summary;
  final List<HistoryEvent> history;
  final IconData icon;
  final bool isOpen;
}

class WorkOrderItem {
  const WorkOrderItem({
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.summary,
    required this.history,
    required this.icon,
    required this.isOpen,
  });

  final String id;
  final String title;
  final String status;
  final PriorityLevel priority;
  final DateTime createdAt;
  final String summary;
  final List<HistoryEvent> history;
  final IconData icon;
  final bool isOpen;
}
