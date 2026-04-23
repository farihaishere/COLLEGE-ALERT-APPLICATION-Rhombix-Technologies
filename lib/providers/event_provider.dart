import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';
import 'package:uuid/uuid.dart';

class EventProvider with ChangeNotifier {
  List<Event> _events = [];
  String _filterCategory = 'All';
  String _searchQuery = '';
  final NotificationService _notificationService = NotificationService();
  final DatabaseService _dbService = DatabaseService();

  List<Event> get events => _events;

  List<Event> get filteredEvents {
    return _events.where((event) {
      final matchesCategory = _filterCategory == 'All' || event.category == _filterCategory;
      final matchesSearch = event.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          event.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          event.location.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  String get filterCategory => _filterCategory;
  String get searchQuery => _searchQuery;

  void setFilterCategory(String category) {
    _filterCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  EventProvider() {
    loadEvents();
  }

  Future<void> loadEvents() async {
    _events = await _dbService.getEvents();
    _events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    notifyListeners();
  }

  Future<void> addEvent(String title, String description, DateTime dateTime, String location, String category) async {
    final id = const Uuid().v4();
    final newEvent = Event(
      id: id,
      title: title,
      description: description,
      dateTime: dateTime,
      location: location,
      category: category,
    );

    await _dbService.insertEvent(newEvent);
    await loadEvents();

    // Schedule notification (using hash code of ID as notification ID)
    if (dateTime.isAfter(DateTime.now())) {
      await _notificationService.scheduleNotification(
        id.hashCode,
        'Campus Event: $title',
        'At $location - ${dateTime.toString()}',
        dateTime.subtract(const Duration(minutes: 10)), // Alert 10 mins before
      );
    }
  }

  Future<void> deleteEvent(String id) async {
    await _dbService.deleteEvent(id);
    await loadEvents();
    await _notificationService.cancelNotification(id.hashCode);
  }
}
