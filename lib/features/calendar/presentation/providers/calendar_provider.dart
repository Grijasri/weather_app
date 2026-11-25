import 'package:flutter/material.dart';
import 'package:weather_app/features/auth/data/auth_repository.dart';
import 'package:weather_app/features/calendar/data/calendar_repository.dart';
import 'package:weather_app/features/calendar/data/model/calendar_event.dart';

class CalendarProvider extends ChangeNotifier {
  final CalendarRepository _calendarRepository =
  CalendarRepository();

  final AuthRepository _authRepository = AuthRepository();

  List<CalendarEvent> events = [];

  bool isLoading = false;
  String? errorMessage;

  // Load Google Calendar events
  Future<void> fetchEvents() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final accessToken =
      await _authRepository.getCalendarAccessToken();

      events = await _calendarRepository.getEvents(
        accessToken,
      );
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Create a new calendar event
  Future<bool> createEvent({
    required String title,
    required String description,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final accessToken =
      await _authRepository.getCalendarAccessToken();

      await _calendarRepository.createEvent(
        accessToken: accessToken,
        title: title,
        description: description,
        startTime: startTime,
        endTime: endTime,
      );

      await fetchEvents();

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Update an existing calendar event
  Future<bool> updateEvent({
    required String eventId,
    required String title,
    required String description,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final accessToken =
      await _authRepository.getCalendarAccessToken();

      await _calendarRepository.updateEvent(
        accessToken: accessToken,
        eventId: eventId,
        title: title,
        description: description,
        startTime: startTime,
        endTime: endTime,
      );

      await fetchEvents();

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Delete an existing calendar event
  Future<bool> deleteEvent({
    required String eventId,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final accessToken =
      await _authRepository.getCalendarAccessToken();

      await _calendarRepository.deleteEvent(
        accessToken: accessToken,
        eventId: eventId,
      );

      await fetchEvents();

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
