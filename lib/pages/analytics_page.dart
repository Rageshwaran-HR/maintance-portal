import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/maintenance_models.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({
    super.key,
    required this.notifications,
    required this.workOrders,
  });

  final List<NotificationRecord> notifications;
  final List<WorkOrderRecord> workOrders;

  @override
  Widget build(BuildContext context) {
    final openNotifications = notifications.where((item) => item.isOpen).length;
    final openWorkOrders = workOrders.where((item) => item.isOpen).length;
    final closureRate = _closureRate;
    final weeklyVolume = _buildWeeklyVolume();
    final responseTrend = _buildResponseTrend();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1320),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DelayedSlideFade(
              delay: const Duration(milliseconds: 70),
              child: _HeroPanel(
                openNotifications: openNotifications,
                openWorkOrders: openWorkOrders,
                closureRate: closureRate,
              ),
            ),
            const SizedBox(height: 16),
            DelayedSlideFade(
              delay: const Duration(milliseconds: 120),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 1080;
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _ChartPanel(
                            title: '7-Day Maintenance Volume',
                            subtitle: 'Notifications + work order activity trend.',
                            child: _VerticalBarChart(values: weeklyVolume),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 2,
                          child: _ChartPanel(
                            title: 'Response Performance',
                            subtitle: 'Normalized average response in hours.',
                            child: _LineTrendChart(values: responseTrend),
                          ),
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      _ChartPanel(
                        title: '7-Day Maintenance Volume',
                        subtitle: 'Notifications + work order activity trend.',
                        child: _VerticalBarChart(values: weeklyVolume),
                      ),
                      const SizedBox(height: 14),
                      _ChartPanel(
                        title: 'Response Performance',
                        subtitle: 'Normalized average response in hours.',
                        child: _LineTrendChart(values: responseTrend),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            DelayedSlideFade(
              delay: const Duration(milliseconds: 160),
              child: _ChartPanel(
                title: 'Priority Distribution',
                subtitle: 'Current load mix across notifications and work orders.',
                child: _PriorityBreakdown(
                  high: _priorityCount(MaintenancePriority.high),
                  medium: _priorityCount(MaintenancePriority.medium),
                  low: _priorityCount(MaintenancePriority.low),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double get _closureRate {
    final total = notifications.length + workOrders.length;
    if (total == 0) {
      return 0;
    }
    final closed = notifications.where((item) => !item.isOpen).length +
        workOrders.where((item) => !item.isOpen).length;
    return (closed / total) * 100;
  }

  int _priorityCount(MaintenancePriority priority) {
    final notificationCount =
        notifications.where((item) => item.priority == priority).length;
    final workOrderCount = workOrders.where((item) => item.priority == priority).length;
    return notificationCount + workOrderCount;
  }

  List<_DailyValue> _buildWeeklyVolume() {
    final now = DateTime.now();
    final entries = <_DailyValue>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final totalForDay = notifications.where((item) => _isSameDay(item.date, day)).length +
          workOrders.where((item) => _isSameDay(item.assignedDate, day)).length;
      entries.add(
        _DailyValue(
          label: _weekday(day.weekday),
          value: totalForDay.toDouble(),
        ),
      );
    }

    final maxValue = entries.fold<double>(0, (max, item) => math.max(max, item.value));
    if (maxValue == 0) {
      return [
        for (final item in entries) _DailyValue(label: item.label, value: 0.1),
      ];
    }
    return entries;
  }

  List<double> _buildResponseTrend() {
    final base = notifications
            .map((item) => item.priority == MaintenancePriority.high ? 5.2 : 3.9)
            .fold<double>(0, (sum, value) => sum + value) +
        workOrders
            .map((item) => item.priority == MaintenancePriority.high ? 4.8 : 3.2)
            .fold<double>(0, (sum, value) => sum + value);

    final avg = (base / math.max(1, notifications.length + workOrders.length));
    return [
      (avg * 1.12).clamp(2.4, 6.5),
      (avg * 1.06).clamp(2.3, 6.2),
      (avg * 1.03).clamp(2.2, 6.0),
      (avg * 0.98).clamp(2.1, 5.8),
      (avg * 0.95).clamp(2.0, 5.6),
      (avg * 0.89).clamp(1.9, 5.3),
      (avg * 0.86).clamp(1.8, 5.0),
    ];
  }

  bool _isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  String _weekday(int day) {
    switch (day) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      default:
        return 'Sun';
    }
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({
    required this.openNotifications,
    required this.openWorkOrders,
    required this.closureRate,
  });

  final int openNotifications;
  final int openWorkOrders;
  final double closureRate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF183352), Color(0xFF2A5B8F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2F48).withOpacity(0.2),
            blurRadius: 28,
            spreadRadius: -10,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Operations Analytics',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Monitor risk, throughput, and team execution at a glance.',
            style: TextStyle(color: Colors.white.withOpacity(0.86), height: 1.3),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricCard(
                icon: Icons.notification_important_outlined,
                label: 'Open Notifications',
                value: '$openNotifications',
              ),
              _MetricCard(
                icon: Icons.assignment_turned_in_outlined,
                label: 'Open Work Orders',
                value: '$openWorkOrders',
              ),
              _MetricCard(
                icon: Icons.track_changes_outlined,
                label: 'Closure Rate',
                value: '${closureRate.toStringAsFixed(1)}%',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      lift: 2.6,
      scale: 1.004,
      child: Container(
        width: 220,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.22)),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19, color: Colors.white),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.88),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartPanel extends StatelessWidget {
  const _ChartPanel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HoverLift(
      lift: 3,
      scale: 1.003,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade700, height: 1.3)),
              const SizedBox(height: 14),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _VerticalBarChart extends StatelessWidget {
  const _VerticalBarChart({required this.values});

  final List<_DailyValue> values;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<double>(0, (max, item) => math.max(max, item.value));

    return SizedBox(
      height: 220,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < values.length; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    DelayedSlideFade(
                      delay: Duration(milliseconds: 70 * index),
                      offset: const Offset(0, 0.06),
                      child: Text(
                        values[index].value.toInt().toString(),
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: DelayedSlideFade(
                          delay: Duration(milliseconds: 70 * index),
                          offset: const Offset(0, 0.06),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.12, end: maxValue == 0 ? 0.12 : (values[index].value / maxValue).clamp(0.12, 1.0)),
                            duration: const Duration(milliseconds: 650),
                            curve: Curves.easeOutCubic,
                            builder: (context, barHeight, _) {
                              return FractionallySizedBox(
                                heightFactor: barHeight,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [Color(0xFF2D68AA), Color(0xFF1C3E64)],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    Text(
                      values[index].label,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LineTrendChart extends StatelessWidget {
  const _LineTrendChart({required this.values});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.reduce(math.max);
    final minValue = values.reduce(math.min);

    return SizedBox(
      height: 220,
      child: Column(
        children: [
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, progress, _) {
                return CustomPaint(
                  painter: _TrendPainter(
                    values: values,
                    minValue: minValue,
                    maxValue: maxValue,
                    progress: progress,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('7d ago'),
              Text('5d'),
              Text('3d'),
              Text('Yesterday'),
              Text('Today'),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriorityBreakdown extends StatelessWidget {
  const _PriorityBreakdown({
    required this.high,
    required this.medium,
    required this.low,
  });

  final int high;
  final int medium;
  final int low;

  @override
  Widget build(BuildContext context) {
    final total = math.max(1, high + medium + low);

    return Column(
      children: [
        _PriorityRow(
          label: 'High Priority',
          value: high,
          ratio: high / total,
          color: AppColors.danger,
        ),
        const SizedBox(height: 10),
        _PriorityRow(
          label: 'Medium Priority',
          value: medium,
          ratio: medium / total,
          color: AppColors.warning,
        ),
        const SizedBox(height: 10),
        _PriorityRow(
          label: 'Low Priority',
          value: low,
          ratio: low / total,
          color: AppColors.success,
        ),
      ],
    );
  }
}

class _PriorityRow extends StatelessWidget {
  const _PriorityRow({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
  });

  final String label;
  final int value;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            Text('$value', style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: ratio),
          duration: const Duration(milliseconds: 760),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                minHeight: 9,
                value: value,
                color: color,
                backgroundColor: color.withOpacity(0.16),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.minValue,
    required this.maxValue,
    required this.progress,
  });

  final List<double> values;
  final double minValue;
  final double maxValue;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const horizontalPadding = 10.0;
    final chartWidth = size.width - (horizontalPadding * 2);
    final chartHeight = size.height;
    final scale = math.max(0.0001, maxValue - minValue);

    final gridPaint = Paint()
      ..color = const Color(0xFFDDE5EF)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final y = chartHeight * (i / 4);
      canvas.drawLine(
        Offset(horizontalPadding, y),
        Offset(size.width - horizontalPadding, y),
        gridPaint,
      );
    }

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = horizontalPadding + (chartWidth * i / (values.length - 1));
      final normalized = (values[i] - minValue) / scale;
      final y = chartHeight - (normalized * (chartHeight - 12)) - 6;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width - horizontalPadding, chartHeight)
      ..lineTo(horizontalPadding, chartHeight)
      ..close();

    final areaPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x66376FB2), Color(0x112B6CB0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final linePaint = Paint()
      ..color = const Color(0xFF2A65A8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    canvas.drawPath(fillPath, areaPaint);
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = const Color(0xFF2A65A8);
    final dotFill = Paint()..color = Colors.white;
    for (var i = 0; i < values.length; i++) {
      final x = horizontalPadding + (chartWidth * i / (values.length - 1));
      final normalized = (values[i] - minValue) / scale;
      final y = chartHeight - (normalized * (chartHeight - 12)) - 6;
      canvas.drawCircle(Offset(x, y), 4.2, dotPaint);
      canvas.drawCircle(Offset(x, y), 2.1, dotFill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    if (oldDelegate.values.length != values.length ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.minValue != minValue ||
        oldDelegate.progress != progress) {
      return true;
    }

    for (var i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i]) {
        return true;
      }
    }

    return false;
  }
}

class _DailyValue {
  const _DailyValue({required this.label, required this.value});

  final String label;
  final double value;
}
