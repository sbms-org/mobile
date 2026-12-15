import 'package:intl/intl.dart';

final NumberFormat _whole = NumberFormat.decimalPattern('en');
final DateFormat _date = DateFormat('EEE, d MMM');
final DateFormat _longDate = DateFormat('d MMM yyyy');
final DateFormat _dateTime = DateFormat('EEE, d MMM • HH:mm');
final DateFormat _time = DateFormat('HH:mm');

String money(int? minor, {String currency = 'ETB'}) {
  if (minor == null) return '—';
  return '$currency ${_whole.format(minor / 100)}';
}

String dateLabel(dynamic value) {
  final date = _parse(value);
  return date == null ? '—' : _date.format(date.toLocal());
}

String longDateLabel(dynamic value) {
  final date = _parse(value);
  return date == null ? '—' : _longDate.format(date.toLocal());
}

String dateTimeLabel(dynamic value) {
  final date = _parse(value);
  return date == null ? '—' : _dateTime.format(date.toLocal());
}

String timeLabel(dynamic value) {
  final date = _parse(value);
  return date == null ? '—' : _time.format(date.toLocal());
}

DateTime? _parse(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  return DateTime.tryParse(value.toString());
}

String relativeLabel(dynamic value) {
  final date = _parse(value);
  if (date == null) return '';
  final diff = DateTime.now().difference(date.toLocal());
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return dateLabel(date);
}

String initialsOf(String? name) {
  final parts = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'S';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}
