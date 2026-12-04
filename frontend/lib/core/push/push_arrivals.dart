import 'dart:async';

/// Something arrived over push while the app was open.
///
/// A broadcast anyone on screen may listen to, so a screen that shows what a push may have
/// changed — the home screen's instant-sale prices — reads again without the push service
/// knowing it exists. The push carries no type the app can switch on, so a listener refreshes on
/// any arrival; a refresh is one cheap read, and pushes are few.
class PushArrivals {
  final StreamController<void> _arrivals = StreamController<void>.broadcast();

  Stream<void> get stream => _arrivals.stream;

  void announce() => _arrivals.add(null);
}
