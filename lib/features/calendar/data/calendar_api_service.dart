import 'dart:convert';
import 'package:http/http.dart' as http;

class CalendarApiService {
  static const String _baseUrl =
      'https://www.googleapis.com/calendar/v3';

  // Fetch Google Calendar events within a date range
  Future<List<Map<String, dynamic>>> getEvents(
      String accessToken, {
        required DateTime timeMin,
        required DateTime timeMax,
      }) async {
    final List<Map<String, dynamic>> allEvents = [];

    String? pageToken;

    do {
      final queryParameters = <String, String>{
        'maxResults': '2500',
        'orderBy': 'startTime',
        'singleEvents': 'true',
        'timeMin': timeMin.toUtc().toIso8601String(),
        'timeMax': timeMax.toUtc().toIso8601String(),
      };

      if (pageToken != null) {
        queryParameters['pageToken'] = pageToken;
      }

      final url = Uri.parse(
        '$_baseUrl/calendars/primary/events',
      ).replace(queryParameters: queryParameters);

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List events = data['items'] ?? [];

        allEvents.addAll(
          events.cast<Map<String, dynamic>>(),
        );

        pageToken = data['nextPageToken'];
      } else {
        throw Exception(
          'Failed to fetch events: ${response.body}',
        );
      }
    } while (pageToken != null);

    return allEvents;
  }

  // Create a new Google Calendar event
  Future<void> createEvent({
    required String accessToken,
    required String title,
    required String description,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/calendars/primary/events',
    );

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'summary': title,
        'description': description,
        'start': {
          'dateTime': startTime.toUtc().toIso8601String(),
        },
        'end': {
          'dateTime': endTime.toUtc().toIso8601String(),
        },
      }),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        'Failed to create event: ${response.body}',
      );
    }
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
    final url = Uri.parse(
      '$_baseUrl/calendars/primary/events/$eventId',
    );

    final response = await http.patch(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'summary': title,
        'description': description,
        'start': {
          'dateTime': startTime.toUtc().toIso8601String(),
        },
        'end': {
          'dateTime': endTime.toUtc().toIso8601String(),
        },
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to update event: ${response.body}',
      );
    }
  }

  // Delete an existing Google Calendar event
  Future<void> deleteEvent({
    required String accessToken,
    required String eventId,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/calendars/primary/events/$eventId',
    );

    final response = await http.delete(
      url,
      headers: {
        'Authorization': 'Bearer $accessToken',
      },
    );

    if (response.statusCode != 204 &&
        response.statusCode != 200) {
      throw Exception(
        'Failed to delete event: ${response.body}',
      );
    }
  }
}
