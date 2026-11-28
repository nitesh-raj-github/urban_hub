import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_hub/core/models.dart';
import 'package:urban_hub/core/seed.dart';

abstract class AppRepository {
  Future<void> ensureCatalog();
  Future<List<Vehicle>> vehicles(String kind);
  Future<List<RoomListing>> rooms();
  Future<List<Place>> places();
  Future<List<JobPost>> jobs();
  Stream<List<Booking>> watchBookings(String uid);
  Stream<List<TripPlan>> watchTrips(String uid);
  Stream<List<JobApplication>> watchApplications(String uid);
  Future<void> createBooking(Booking booking);
  Future<void> cancelBooking(String id);
  Future<void> createTrip(TripPlan trip);
  Future<void> deleteTrip(String id);
  Future<void> createApplication(JobApplication application);
}

class FirebaseRepository implements AppRepository {
  FirebaseRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<void> ensureCatalog() async {
    final existing = await _db.collection('cabs').limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = _db.batch();
    void put(String collection, String id, Map<String, dynamic> data) {
      batch.set(_db.collection(collection).doc(id), data);
    }

    for (final item in SeedData.cabs) {
      put('cabs', item.id, item.toJson());
    }
    for (final item in SeedData.bikes) {
      put('bikes', item.id, item.toJson());
    }
    for (final item in SeedData.rooms) {
      put('rooms', item.id, item.toJson());
    }
    for (final item in SeedData.places) {
      put('places', item.id, item.toJson());
    }
    for (final item in SeedData.jobs) {
      put('jobs', item.id, item.toJson());
    }
    await batch.commit();
  }

  @override
  Future<List<Vehicle>> vehicles(String kind) async {
    final snap = await _db.collection(kind == 'bike' ? 'bikes' : 'cabs').get();
    return snap.docs
        .map((doc) => Vehicle.fromJson(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<List<RoomListing>> rooms() async {
    final snap = await _db.collection('rooms').get();
    return snap.docs
        .map((doc) => RoomListing.fromJson(doc.id, doc.data()))
        .toList();
  }

  @override
  Future<List<Place>> places() async {
    final snap = await _db.collection('places').get();
    return snap.docs.map((doc) => Place.fromJson(doc.id, doc.data())).toList();
  }

  @override
  Future<List<JobPost>> jobs() async {
    final snap = await _db.collection('jobs').get();
    return snap.docs.map((doc) => JobPost.fromJson(doc.id, doc.data())).toList();
  }

  @override
  Stream<List<Booking>> watchBookings(String uid) {
    return _db
        .collection('bookings')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final rows = snap.docs
          .map((doc) => Booking.fromJson(doc.id, doc.data()))
          .toList();
      rows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return rows;
    });
  }

  @override
  Stream<List<TripPlan>> watchTrips(String uid) {
    return _db
        .collection('trips')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final rows = snap.docs
          .map((doc) => TripPlan.fromJson(doc.id, doc.data()))
          .toList();
      rows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return rows;
    });
  }

  @override
  Stream<List<JobApplication>> watchApplications(String uid) {
    return _db
        .collection('applications')
        .where('userId', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final rows = snap.docs
          .map((doc) => JobApplication.fromJson(doc.id, doc.data()))
          .toList();
      rows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return rows;
    });
  }

  @override
  Future<void> createBooking(Booking booking) {
    return _db.collection('bookings').doc(booking.id).set(booking.toJson());
  }

  @override
  Future<void> cancelBooking(String id) {
    return _db.collection('bookings').doc(id).update({'status': 'cancelled'});
  }

  @override
  Future<void> createTrip(TripPlan trip) {
    return _db.collection('trips').doc(trip.id).set(trip.toJson());
  }

  @override
  Future<void> deleteTrip(String id) {
    return _db.collection('trips').doc(id).delete();
  }

  @override
  Future<void> createApplication(JobApplication application) {
    return _db
        .collection('applications')
        .doc(application.id)
        .set(application.toJson());
  }
}

class DemoRepository implements AppRepository {
  DemoRepository(this.prefs);

  final SharedPreferences prefs;
  final _changed = StreamController<void>.broadcast();

  static const _bookingsKey = 'uh_bookings';
  static const _tripsKey = 'uh_trips';
  static const _appsKey = 'uh_applications';

  @override
  Future<void> ensureCatalog() async {}

  @override
  Future<List<Vehicle>> vehicles(String kind) async {
    return List<Vehicle>.of(kind == 'bike' ? SeedData.bikes : SeedData.cabs);
  }

  @override
  Future<List<RoomListing>> rooms() async => List<RoomListing>.of(SeedData.rooms);

  @override
  Future<List<Place>> places() async => List<Place>.of(SeedData.places);

  @override
  Future<List<JobPost>> jobs() async => List<JobPost>.of(SeedData.jobs);

  @override
  Stream<List<Booking>> watchBookings(String uid) {
    return _watch(
      key: _bookingsKey,
      decode: (row) => Booking.fromJson(row['id'] as String, row),
      where: (row) => row.userId == uid,
      sort: (a, b) => b.createdAt.compareTo(a.createdAt),
    );
  }

  @override
  Stream<List<TripPlan>> watchTrips(String uid) {
    return _watch(
      key: _tripsKey,
      decode: (row) => TripPlan.fromJson(row['id'] as String, row),
      where: (row) => row.userId == uid,
      sort: (a, b) => b.createdAt.compareTo(a.createdAt),
    );
  }

  @override
  Stream<List<JobApplication>> watchApplications(String uid) {
    return _watch(
      key: _appsKey,
      decode: (row) => JobApplication.fromJson(row['id'] as String, row),
      where: (row) => row.userId == uid,
      sort: (a, b) => b.createdAt.compareTo(a.createdAt),
    );
  }

  @override
  Future<void> createBooking(Booking booking) =>
      _add(_bookingsKey, booking.toJson());

  @override
  Future<void> cancelBooking(String id) async {
    final rows = _read(_bookingsKey);
    final index = rows.indexWhere((row) => row['id'] == id);
    if (index < 0) return;
    rows[index]['status'] = 'cancelled';
    await _write(_bookingsKey, rows);
    _changed.add(null);
  }

  @override
  Future<void> createTrip(TripPlan trip) => _add(_tripsKey, trip.toJson());

  @override
  Future<void> deleteTrip(String id) async {
    final rows = _read(_tripsKey).where((row) => row['id'] != id).toList();
    await _write(_tripsKey, rows);
    _changed.add(null);
  }

  @override
  Future<void> createApplication(JobApplication application) =>
      _add(_appsKey, application.toJson());

  Stream<List<T>> _watch<T>({
    required String key,
    required T Function(Map<String, dynamic>) decode,
    required bool Function(T) where,
    required int Function(T, T) sort,
  }) {
    return Stream<List<T>>.multi((listener) {
      void emit() {
        final rows = _read(key).map(decode).where(where).toList()..sort(sort);
        listener.add(rows);
      }

      emit();
      final sub = _changed.stream.listen((_) => emit());
      listener.onCancel = sub.cancel;
    });
  }

  Future<void> _add(String key, Map<String, dynamic> row) async {
    final rows = _read(key)..add(row);
    await _write(key, rows);
    _changed.add(null);
  }

  List<Map<String, dynamic>> _read(String key) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> _write(String key, List<Map<String, dynamic>> rows) {
    return prefs.setString(key, jsonEncode(rows));
  }
}
