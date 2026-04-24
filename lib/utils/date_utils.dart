String _pad(int value) => value.toString().padLeft(2, '0');

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(DateTime date) {
  final month = _months[date.month - 1];
  return '$month ${date.day}, ${date.year}';
}

String formatDateTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final suffix = date.hour >= 12 ? 'PM' : 'AM';
  return '${formatDate(date)} ${_pad(hour)}:${_pad(date.minute)} $suffix';
}
