import 'package:flutter/foundation.dart';
import 'package:device_calendar/device_calendar.dart' as dc;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/event.dart';

class CalendarSyncService {
  static final dc.DeviceCalendarPlugin _deviceCalendarPlugin = dc.DeviceCalendarPlugin();
  static bool _initialized = false;

  static void initialize() {
    if (!_initialized) {
      tz.initializeTimeZones();
      _initialized = true;
    }
  }

  /// Add or update the event on the device's Google Calendar.
  /// If it succeeds, it returns the device calendar event ID.
  static Future<String?> syncEventToDevice(Event event) async {
    try {
      initialize();

      // 1. Check/request permission
      final permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
      if (permissionsGranted.isSuccess != true || permissionsGranted.data != true) {
        return null;
      }

      // 2. Fetch calendars
      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      if (calendarsResult.isSuccess != true || calendarsResult.data == null || calendarsResult.data!.isEmpty) {
        return null;
      }

      // Search for writeable Google/Gmail calendar
      dc.Calendar? targetCalendar;
      for (final cal in calendarsResult.data!) {
        if (cal.isReadOnly == false &&
            (cal.accountName?.toLowerCase().contains('gmail') == true ||
             cal.name?.toLowerCase().contains('google') == true)) {
          targetCalendar = cal;
          break;
        }
      }

      // Fallback to first writable calendar if Google calendar is not found
      targetCalendar ??= calendarsResult.data!.firstWhere(
        (cal) => cal.isReadOnly == false,
        orElse: () => calendarsResult.data!.first,
      );

      if (targetCalendar.isReadOnly == true) {
        return null; // Cannot write to read-only calendar
      }

      final calendarId = targetCalendar.id;
      if (calendarId == null) return null;

      // 3. Build dc.Event
      final dcEvent = dc.Event(
        calendarId,
        eventId: event.deviceCalendarEventId,
        title: "Catering Event: ${event.eventName}",
        description: "Client: ${event.clientName}\nPhone: ${event.mobileNumber}\nType: ${event.eventType}\nGuests: ${event.guestCount}\nVenue: ${event.venue}\nNotes: ${event.notes}",
        location: event.venue,
        start: tz.TZDateTime.from(event.eventDate, tz.local),
        end: tz.TZDateTime.from(event.endTime, tz.local),
      );

      // Add reminders (e.g. 1 day [1440 mins] and 2 hours [120 mins] before the event)
      dcEvent.reminders = [
        dc.Reminder(minutes: 120),
        dc.Reminder(minutes: 1440),
      ];

      // 4. Create or update in calendar
      final createOrUpdateResult = await _deviceCalendarPlugin.createOrUpdateEvent(dcEvent);
      if (createOrUpdateResult?.isSuccess == true) {
        return createOrUpdateResult?.data; // The calendar event ID
      }
    } catch (e) {
      debugPrint("Error syncing event to calendar: $e");
    }
    return null;
  }

  /// Remove event from device calendar if we have the IDs.
  static Future<bool> deleteEventFromDevice(String calendarId, String deviceEventId) async {
    try {
      initialize();
      final permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
      if (permissionsGranted.isSuccess != true || permissionsGranted.data != true) {
        return false;
      }

      final deleteResult = await _deviceCalendarPlugin.deleteEvent(calendarId, deviceEventId);
      return deleteResult.isSuccess == true && deleteResult.data == true;
    } catch (e) {
      debugPrint("Error deleting event: $e");
    }
    return false;
  }

  /// Search and delete event from all writable calendars based on the event title.
  static Future<bool> deleteEventBySearch(Event event) async {
    try {
      initialize();
      final permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
      if (permissionsGranted.isSuccess != true || permissionsGranted.data != true) {
        return false;
      }

      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      if (calendarsResult.isSuccess != true || calendarsResult.data == null) {
        return false;
      }

      for (final cal in calendarsResult.data!) {
        if (cal.isReadOnly == false && cal.id != null) {
          final eventsResult = await _deviceCalendarPlugin.retrieveEvents(
            cal.id,
            dc.RetrieveEventsParams(
              startDate: event.eventDate.subtract(const Duration(days: 1)),
              endDate: event.endTime.add(const Duration(days: 1)),
            ),
          );
          if (eventsResult.isSuccess == true && eventsResult.data != null) {
            for (final dcEv in eventsResult.data!) {
              if (dcEv.title == "Catering Event: ${event.eventName}" && dcEv.eventId != null) {
                final deleteRes = await _deviceCalendarPlugin.deleteEvent(cal.id, dcEv.eventId);
                if (deleteRes.isSuccess == true) {
                  return true;
                }
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error searching/deleting event: $e");
    }
    return false;
  }
}
