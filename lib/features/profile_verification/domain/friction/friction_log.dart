import 'friction_event.dart';

class FrictionLog {
  final List<FrictionEvent> _events = [];

  List<FrictionEvent> get events => List.unmodifiable(_events);

  int get count => _events.length;

  FrictionEvent? get lastEvent => _events.isEmpty ? null : _events.last;

  void add(FrictionEvent event) => _events.add(event);
}