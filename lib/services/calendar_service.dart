import 'package:device_calendar/device_calendar.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/event_model.dart';

class CalendarService {
  final DeviceCalendarPlugin _deviceCalendarPlugin = DeviceCalendarPlugin();

  Future<bool> addToCalendar(Event event) async {
    var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();
    if (permissionsGranted.isSuccess && !permissionsGranted.data!) {
      permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
      if (!permissionsGranted.isSuccess || !permissionsGranted.data!) {
        return false;
      }
    }

    final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
    if (!calendarsResult.isSuccess || calendarsResult.data!.isEmpty) {
      return false;
    }

    // Use the first writable calendar
    final calendar = calendarsResult.data!.firstWhere((c) => !c.isReadOnly!, orElse: () => calendarsResult.data!.first);

    final eventToCreate = Event(
      calendar.id,
      title: event.title,
      description: event.description,
      location: event.location,
      start: tz.TZDateTime.from(event.dateTime, tz.local),
      end: tz.TZDateTime.from(event.dateTime.add(const Duration(hours: 1)), tz.local),
    );

    final createEventResult = await _deviceCalendarPlugin.createOrUpdateEvent(eventToCreate);
    return createEventResult?.isSuccess ?? false;
  }
}
