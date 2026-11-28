class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
  });

  final String uid;
  final String name;
  final String email;
  final String phone;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
      };

  factory AppUser.fromJson(String uid, Map<String, dynamic> json) {
    return AppUser(
      uid: uid,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.kind,
    required this.name,
    required this.category,
    required this.fuel,
    required this.seats,
    required this.hourlyRate,
    required this.weeklyRate,
    required this.rating,
    required this.accent,
    required this.blurb,
  });

  final String id;
  final String kind;
  final String name;
  final String category;
  final String fuel;
  final int seats;
  final double hourlyRate;
  final double weeklyRate;
  final double rating;
  final int accent;
  final String blurb;

  Map<String, dynamic> toJson() => {
        'kind': kind,
        'name': name,
        'category': category,
        'fuel': fuel,
        'seats': seats,
        'hourlyRate': hourlyRate,
        'weeklyRate': weeklyRate,
        'rating': rating,
        'accent': accent,
        'blurb': blurb,
      };

  factory Vehicle.fromJson(String id, Map<String, dynamic> json) {
    return Vehicle(
      id: id,
      kind: json['kind'] as String? ?? 'cab',
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      fuel: json['fuel'] as String? ?? '',
      seats: _asInt(json['seats']),
      hourlyRate: _asDouble(json['hourlyRate']),
      weeklyRate: _asDouble(json['weeklyRate']),
      rating: _asDouble(json['rating']),
      accent: _asInt(json['accent'], fallback: 0xFF0E7C72),
      blurb: json['blurb'] as String? ?? '',
    );
  }
}

class RoomListing {
  const RoomListing({
    required this.id,
    required this.title,
    required this.type,
    required this.area,
    required this.dailyRate,
    required this.monthlyRate,
    required this.guests,
    required this.rating,
    required this.accent,
    required this.amenities,
    required this.blurb,
  });

  final String id;
  final String title;
  final String type;
  final String area;
  final double dailyRate;
  final double monthlyRate;
  final int guests;
  final double rating;
  final int accent;
  final List<String> amenities;
  final String blurb;

  Map<String, dynamic> toJson() => {
        'title': title,
        'type': type,
        'area': area,
        'dailyRate': dailyRate,
        'monthlyRate': monthlyRate,
        'guests': guests,
        'rating': rating,
        'accent': accent,
        'amenities': amenities,
        'blurb': blurb,
      };

  factory RoomListing.fromJson(String id, Map<String, dynamic> json) {
    return RoomListing(
      id: id,
      title: json['title'] as String? ?? '',
      type: json['type'] as String? ?? '',
      area: json['area'] as String? ?? '',
      dailyRate: _asDouble(json['dailyRate']),
      monthlyRate: _asDouble(json['monthlyRate']),
      guests: _asInt(json['guests']),
      rating: _asDouble(json['rating']),
      accent: _asInt(json['accent'], fallback: 0xFF0E7C72),
      amenities: _asStrings(json['amenities']),
      blurb: json['blurb'] as String? ?? '',
    );
  }
}

class Place {
  const Place({
    required this.id,
    required this.kind,
    required this.name,
    required this.area,
    required this.tag,
    required this.rating,
    required this.distanceKm,
    required this.price,
    required this.when,
    required this.accent,
    required this.blurb,
  });

  final String id;
  final String kind;
  final String name;
  final String area;
  final String tag;
  final double rating;
  final double distanceKm;
  final String price;
  final String when;
  final int accent;
  final String blurb;

  Map<String, dynamic> toJson() => {
        'kind': kind,
        'name': name,
        'area': area,
        'tag': tag,
        'rating': rating,
        'distanceKm': distanceKm,
        'price': price,
        'when': when,
        'accent': accent,
        'blurb': blurb,
      };

  factory Place.fromJson(String id, Map<String, dynamic> json) {
    return Place(
      id: id,
      kind: json['kind'] as String? ?? 'restaurant',
      name: json['name'] as String? ?? '',
      area: json['area'] as String? ?? '',
      tag: json['tag'] as String? ?? '',
      rating: _asDouble(json['rating']),
      distanceKm: _asDouble(json['distanceKm']),
      price: json['price'] as String? ?? '',
      when: json['when'] as String? ?? '',
      accent: _asInt(json['accent'], fallback: 0xFF0E7C72),
      blurb: json['blurb'] as String? ?? '',
    );
  }
}

class JobPost {
  const JobPost({
    required this.id,
    required this.title,
    required this.company,
    required this.area,
    required this.type,
    required this.salary,
    required this.tags,
    required this.posted,
    required this.accent,
    required this.blurb,
  });

  final String id;
  final String title;
  final String company;
  final String area;
  final String type;
  final String salary;
  final List<String> tags;
  final String posted;
  final int accent;
  final String blurb;

  Map<String, dynamic> toJson() => {
        'title': title,
        'company': company,
        'area': area,
        'type': type,
        'salary': salary,
        'tags': tags,
        'posted': posted,
        'accent': accent,
        'blurb': blurb,
      };

  factory JobPost.fromJson(String id, Map<String, dynamic> json) {
    return JobPost(
      id: id,
      title: json['title'] as String? ?? '',
      company: json['company'] as String? ?? '',
      area: json['area'] as String? ?? '',
      type: json['type'] as String? ?? '',
      salary: json['salary'] as String? ?? '',
      tags: _asStrings(json['tags']),
      posted: json['posted'] as String? ?? '',
      accent: _asInt(json['accent'], fallback: 0xFF0E7C72),
      blurb: json['blurb'] as String? ?? '',
    );
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.userId,
    required this.service,
    required this.itemId,
    required this.itemName,
    required this.plan,
    required this.start,
    required this.quantity,
    required this.amount,
    required this.status,
    required this.detail,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String service;
  final String itemId;
  final String itemName;
  final String plan;
  final DateTime start;
  final int quantity;
  final double amount;
  final String status;
  final String detail;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'service': service,
        'itemId': itemId,
        'itemName': itemName,
        'plan': plan,
        'start': start.toIso8601String(),
        'quantity': quantity,
        'amount': amount,
        'status': status,
        'detail': detail,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Booking.fromJson(String id, Map<String, dynamic> json) {
    return Booking(
      id: id,
      userId: json['userId'] as String? ?? '',
      service: json['service'] as String? ?? '',
      itemId: json['itemId'] as String? ?? '',
      itemName: json['itemName'] as String? ?? '',
      plan: json['plan'] as String? ?? '',
      start: _asDate(json['start']),
      quantity: _asInt(json['quantity']),
      amount: _asDouble(json['amount']),
      status: json['status'] as String? ?? 'confirmed',
      detail: json['detail'] as String? ?? '',
      createdAt: _asDate(json['createdAt']),
    );
  }
}

class TripPlan {
  const TripPlan({
    required this.id,
    required this.userId,
    required this.title,
    required this.destination,
    required this.start,
    required this.end,
    required this.budget,
    required this.notes,
    required this.stops,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String destination;
  final DateTime start;
  final DateTime end;
  final double budget;
  final String notes;
  final List<String> stops;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'destination': destination,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'budget': budget,
        'notes': notes,
        'stops': stops,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TripPlan.fromJson(String id, Map<String, dynamic> json) {
    return TripPlan(
      id: id,
      userId: json['userId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      destination: json['destination'] as String? ?? '',
      start: _asDate(json['start']),
      end: _asDate(json['end']),
      budget: _asDouble(json['budget']),
      notes: json['notes'] as String? ?? '',
      stops: _asStrings(json['stops']),
      createdAt: _asDate(json['createdAt']),
    );
  }
}

class JobApplication {
  const JobApplication({
    required this.id,
    required this.userId,
    required this.jobId,
    required this.jobTitle,
    required this.company,
    required this.note,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String jobId;
  final String jobTitle;
  final String company;
  final String note;
  final String status;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'jobId': jobId,
        'jobTitle': jobTitle,
        'company': company,
        'note': note,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };

  factory JobApplication.fromJson(String id, Map<String, dynamic> json) {
    return JobApplication(
      id: id,
      userId: json['userId'] as String? ?? '',
      jobId: json['jobId'] as String? ?? '',
      jobTitle: json['jobTitle'] as String? ?? '',
      company: json['company'] as String? ?? '',
      note: json['note'] as String? ?? '',
      status: json['status'] as String? ?? 'submitted',
      createdAt: _asDate(json['createdAt']),
    );
  }
}

class BookRequest {
  const BookRequest({
    required this.service,
    required this.itemId,
    required this.title,
    required this.subtitle,
    required this.blurb,
    required this.primaryPlan,
    required this.secondaryPlan,
    required this.primaryRate,
    required this.secondaryRate,
    required this.primaryUnit,
    required this.secondaryUnit,
    required this.routeMode,
    required this.accent,
    required this.maxPrimary,
    required this.maxSecondary,
  });

  final String service;
  final String itemId;
  final String title;
  final String subtitle;
  final String blurb;
  final String primaryPlan;
  final String secondaryPlan;
  final double primaryRate;
  final double secondaryRate;
  final String primaryUnit;
  final String secondaryUnit;
  final String routeMode;
  final int accent;
  final int maxPrimary;
  final int maxSecondary;
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

int _asInt(dynamic value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? fallback;
}

DateTime _asDate(dynamic value) {
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  try {
    final dynamic stamped = value;
    final result = stamped.toDate();
    if (result is DateTime) return result;
  } catch (_) {}
  return DateTime.now();
}

List<String> _asStrings(dynamic value) {
  if (value is! List) return const [];
  return value.map((item) => item.toString()).toList();
}
