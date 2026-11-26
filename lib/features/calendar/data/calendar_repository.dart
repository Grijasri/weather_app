
import 'package:weather_app/features/calendar/data/calendar_api_service.dart';
import 'package:weather_app/features/calendar/data/model/calendar_event.dart';

class CalendarRepository {
  final CalendarApiService _calendarApiService =
  CalendarApiService();

  // Fetch events and convert JSON into CalendarEvent objects
  Future<List<CalendarEvent>> getEvents(
      String accessToken, {
        required DateTime timeMin,
        required DateTime timeMax,
      }) async {
    final eventData = await _calendarApiService.getEvents(
      accessToken,
      timeMin: timeMin,
      timeMax: timeMax,
    );

    return eventData
        .map((json) => CalendarEvent.fromJson(json))
        .toList();
  }

  // Create a new event in Google Calendar
  Future<void> createEvent({
    required String accessToken,
    required String title,
    required String description,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    await _calendarApiService.createEvent(
      accessToken: accessToken,
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime,
    );
  }

  // Update an existing Google Calendar event
  Future<void> updateEvent({
    required String accessToken,
    required String eventId,
    required String title,
    required String description,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    await _calendarApiService.updateEvent(
      accessToken: accessToken,
      eventId: eventId,
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime,
    );
  }

  // Delete an existing Google Calendar event
  Future<void> deleteEvent({
    required String accessToken,
    required String eventId,
  }) async {
    await _calendarApiService.deleteEvent(
      accessToken: accessToken,
      eventId: eventId,
    );
  }
}
