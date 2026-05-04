import 'dart:async';

/// A simple global Event Bus using Dart Streams.
class AppEventBus {
  // Singleton pattern so the whole app shares one bus
  static final AppEventBus _instance = AppEventBus._internal();
  factory AppEventBus() => _instance;
  AppEventBus._internal();

  final StreamController<dynamic> _controller = StreamController<dynamic>.broadcast();

  /// Listen for a specific type of event
  Stream<T> on<T>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  /// Fire an event onto the bus
  void fire(dynamic event) {
    _controller.add(event);
  }
}

class AppStateStore {
  static final AppStateStore _instance = AppStateStore._internal();
  factory AppStateStore() => _instance;
  AppStateStore._internal();

  // The persistent data
  String selectedLocation = 'None';
}

// ==========================================
// 📝 Define your App Events down here
// ==========================================

class MapLocationSelectedEvent {
  final String locationName;
  MapLocationSelectedEvent(this.locationName);
}

class UserLogoutEvent {}