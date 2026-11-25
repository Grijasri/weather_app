class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final DateTime? startTime;
  final DateTime? endTime;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    this.startTime,
    this.endTime,
  });

  // Convert Google Calendar JSON into a Dart object
  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? start =
    json['start'] as Map<String, dynamic>?;

    final Map<String, dynamic>? end =
    json['end'] as Map<String, dynamic>?;

    return CalendarEvent(
      id: json['id'] as String? ?? '',
      title: json['summary'] as String? ?? 'No Title',
      description: json['description'] as String? ?? '',

      startTime: DateTime.tryParse(
        (start?['dateTime'] ?? start?['date']) as String? ?? '',
      ),

      endTime: DateTime.tryParse(
        (end?['dateTime'] ?? end?['date']) as String? ?? '',
      ),
    );
  }
}
