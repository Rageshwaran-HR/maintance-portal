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
        return const Color(0xFFD64545);
      case PriorityLevel.medium:
        return const Color(0xFFCC8A16);
      case PriorityLevel.low:
        return const Color(0xFF1F8E58);
    }
  }

  Color get softBackground => color.withValues(alpha: 0.12);
}

class HistoryEvent {
  const HistoryEvent({
    required this.timestamp,
    required this.title,
    required this.description,
    this.actor,
  });

  final DateTime timestamp;
  final String title;
  final String description;
  final String? actor;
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
    required this.site,
    this.assignedTo,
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
  final String site;
  final String? assignedTo;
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
    required this.site,
    required this.requester,
    this.dueDate,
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
  final String site;
  final String requester;
  final DateTime? dueDate;
}
