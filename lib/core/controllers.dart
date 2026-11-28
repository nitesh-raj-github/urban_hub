import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:urban_hub/core/auth_gateway.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._auth) {
    _sub = _auth.userChanges.listen((user) {
      this.user = user;
      initializing = false;
      notifyListeners();
    }, onError: (Object _) {
      initializing = false;
      notifyListeners();
    });
  }

  final AuthGateway _auth;
  late final StreamSubscription<AppUser?> _sub;

  AppUser? user;
  bool initializing = true;

  Future<String?> signIn({
    required String email,
    required String password,
  }) {
    final error = _validateSignIn(email, password);
    if (error != null) return Future.value(error);
    return _auth.signIn(email: email, password: password);
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirm,
  }) {
    final error = _validateSignUp(
      name: name,
      email: email,
      phone: phone,
      password: password,
      confirm: confirm,
    );
    if (error != null) return Future.value(error);
    return _auth.signUp(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

class SessionData extends ChangeNotifier {
  SessionData({required this.repository, required this.uid}) {
    _subs.add(repository.watchBookings(uid).listen(_onBookings, onError: _onError));
    _subs.add(repository.watchTrips(uid).listen(_onTrips, onError: _onError));
    _subs.add(
      repository.watchApplications(uid).listen(_onApplications, onError: _onError),
    );
    _boot();
  }

  final AppRepository repository;
  final String uid;
  final List<StreamSubscription<dynamic>> _subs = [];

  List<Vehicle> cabs = [];
  List<Vehicle> bikes = [];
  List<RoomListing> rooms = [];
  List<Place> places = [];
  List<JobPost> jobs = [];
  List<Booking> bookings = [];
  List<TripPlan> trips = [];
  List<JobApplication> applications = [];

  bool catalogReady = false;
  String? error;
  bool _disposed = false;

  int get activeBookings =>
      bookings.where((booking) => booking.status == 'confirmed').length;

  bool appliedTo(String jobId) =>
      applications.any((application) => application.jobId == jobId);

  Future<void> refreshCatalog() async {
    try {
      await repository.ensureCatalog();
      final loaded = await Future.wait([
        repository.vehicles('cab'),
        repository.vehicles('bike'),
        repository.rooms(),
        repository.places(),
        repository.jobs(),
      ]);
      cabs = loaded[0] as List<Vehicle>
        ..sort((a, b) => a.hourlyRate.compareTo(b.hourlyRate));
      bikes = loaded[1] as List<Vehicle>
        ..sort((a, b) => a.hourlyRate.compareTo(b.hourlyRate));
      rooms = loaded[2] as List<RoomListing>
        ..sort((a, b) => a.dailyRate.compareTo(b.dailyRate));
      places = loaded[3] as List<Place>
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      jobs = loaded[4] as List<JobPost>;
      error = null;
    } catch (caught, stack) {
      debugPrint('Catalog load failed: $caught\n$stack');
      error = 'Could not load listings. Check the connection and Firebase rules.';
    }
    catalogReady = true;
    if (!_disposed) notifyListeners();
  }

  Future<void> book(Booking booking) => repository.createBooking(booking);

  Future<void> cancelBooking(String id) => repository.cancelBooking(id);

  Future<void> saveTrip(TripPlan trip) => repository.createTrip(trip);

  Future<void> deleteTrip(String id) => repository.deleteTrip(id);

  Future<void> apply(JobApplication application) =>
      repository.createApplication(application);

  Future<void> _boot() => refreshCatalog();

  void _onBookings(List<Booking> value) {
    bookings = value;
    if (!_disposed) notifyListeners();
  }

  void _onTrips(List<TripPlan> value) {
    trips = value;
    if (!_disposed) notifyListeners();
  }

  void _onApplications(List<JobApplication> value) {
    applications = value;
    if (!_disposed) notifyListeners();
  }

  void _onError(Object error, StackTrace stack) {
    debugPrint('Live data failed: $error\n$stack');
  }

  @override
  void dispose() {
    _disposed = true;
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }
}

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? _validateSignIn(String email, String password) {
  if (email.trim().isEmpty || password.isEmpty) {
    return 'Enter your email and password.';
  }
  if (!_emailPattern.hasMatch(email.trim())) {
    return 'Enter a valid email address.';
  }
  return null;
}

String? _validateSignUp({
  required String name,
  required String email,
  required String phone,
  required String password,
  required String confirm,
}) {
  if (name.trim().length < 2) return 'Enter your name.';
  if (!_emailPattern.hasMatch(email.trim())) {
    return 'Enter a valid email address.';
  }
  if (phone.replaceAll(RegExp(r'\D'), '').length != 10) {
    return 'Enter a 10-digit mobile number.';
  }
  if (password.length < 6) return 'Password must be at least 6 characters.';
  if (password != confirm) return 'Passwords do not match.';
  return null;
}
