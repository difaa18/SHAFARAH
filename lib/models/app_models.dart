typedef Json = Map<String, dynamic>;

class Agenda {
  const Agenda(this.time, this.title, this.place, this.status);
  final String time, title, place, status;
}
class Member {
  const Member(this.name, this.initials, this.lastSeen, this.active);
  final String name, initials, lastSeen;
  final bool active;
}
class Cost {
  const Cost(this.title, this.category, this.amount, this.date);
  final String title, category, date;
  final int amount;
}

class User {
  const User({required this.id, required this.name, required this.email, this.phone = ''});
  final String id, name, email, phone;
  factory User.fromJson(Json j) => User(id: '${j['id'] ?? ''}', name: '${j['name'] ?? ''}', email: '${j['email'] ?? ''}', phone: '${j['phone'] ?? ''}');
  Json toJson() => {'id': id, 'name': name, 'email': email, 'phone': phone};
}
class ItineraryItem {
  const ItineraryItem({required this.id, required this.title, required this.place, required this.startsAt, required this.status, this.description = ''});
  final String id, title, place, status, description;
  final DateTime startsAt;
  factory ItineraryItem.fromJson(Json j) => ItineraryItem(id: '${j['id'] ?? ''}', title: '${j['title'] ?? ''}', place: '${j['place'] ?? j['location'] ?? ''}', startsAt: DateTime.tryParse('${j['startsAt'] ?? j['starts_at'] ?? ''}') ?? DateTime.now(), status: '${j['status'] ?? 'planned'}', description: '${j['description'] ?? ''}');
  Json toJson() => {'id': id, 'title': title, 'place': place, 'startsAt': startsAt.toIso8601String(), 'status': status, 'description': description};
}
class TrainSchedule {
  const TrainSchedule({required this.id, required this.operatorName, required this.from, required this.to, required this.departureAt, required this.arrivalAt, required this.priceSar});
  final String id, operatorName, from, to;
  final DateTime departureAt, arrivalAt;
  final double priceSar;
  factory TrainSchedule.fromJson(Json j) => TrainSchedule(id: '${j['id'] ?? ''}', operatorName: '${j['operatorName'] ?? j['operator_name'] ?? ''}', from: '${j['from'] ?? ''}', to: '${j['to'] ?? ''}', departureAt: DateTime.tryParse('${j['departureAt'] ?? j['departure_at'] ?? ''}') ?? DateTime.now(), arrivalAt: DateTime.tryParse('${j['arrivalAt'] ?? j['arrival_at'] ?? ''}') ?? DateTime.now(), priceSar: _number(j['priceSar'] ?? j['price_sar']));
}
class Hotel {
  const Hotel({required this.id, required this.name, required this.city, required this.latitude, required this.longitude, required this.pricePerNightSar, required this.rating, required this.distanceKm});
  final String id, name, city;
  final double latitude, longitude, pricePerNightSar, rating, distanceKm;
  factory Hotel.fromJson(Json j) => Hotel(id: '${j['id'] ?? ''}', name: '${j['name'] ?? ''}', city: '${j['city'] ?? ''}', latitude: _number(j['latitude']), longitude: _number(j['longitude']), pricePerNightSar: _number(j['pricePerNightSar'] ?? j['price_per_night_sar']), rating: _number(j['rating']), distanceKm: _number(j['distanceKm'] ?? j['distance_km']));
}
class TravelDocument {
  const TravelDocument({required this.id, required this.title, required this.status, this.url});
  final String id, title, status;
  final String? url;
  factory TravelDocument.fromJson(Json j) => TravelDocument(id: '${j['id'] ?? ''}', title: '${j['title'] ?? ''}', status: '${j['status'] ?? 'pending'}', url: j['url']?.toString());
}
class ManasikStep {
  const ManasikStep({required this.id, required this.title, required this.description, required this.order, this.completed = false});
  final String id, title, description;
  final int order;
  final bool completed;
  factory ManasikStep.fromJson(Json j) => ManasikStep(id: '${j['id'] ?? ''}', title: '${j['title'] ?? ''}', description: '${j['description'] ?? ''}', order: _number(j['order']).toInt(), completed: j['completed'] == true);
}
class Budget {
  const Budget({required this.id, required this.category, required this.amount, required this.spent});
  final String id, category;
  final double amount, spent;
  factory Budget.fromJson(Json j) => Budget(id: '${j['id'] ?? ''}', category: '${j['category'] ?? ''}', amount: _number(j['amount']), spent: _number(j['spent']));
}
class Expense {
  const Expense({required this.id, required this.title, required this.category, required this.amount, required this.date, this.description = ''});
  final String id, title, category, description;
  final double amount;
  final DateTime date;
  factory Expense.fromJson(Json j) => Expense(id: '${j['id'] ?? ''}', title: '${j['title'] ?? ''}', category: '${j['category'] ?? ''}', amount: _number(j['amount']), date: DateTime.tryParse('${j['date'] ?? ''}') ?? DateTime.now(), description: '${j['description'] ?? ''}');
  Json toJson() => {'id': id, 'title': title, 'category': category, 'amount': amount, 'date': date.toIso8601String(), 'description': description};
}
class ExchangeRate {
  const ExchangeRate({required this.id, required this.base, required this.quote, required this.rate, required this.updatedAt});
  final String id, base, quote;
  final double rate;
  final DateTime updatedAt;
  factory ExchangeRate.fromJson(Json j) => ExchangeRate(id: '${j['id'] ?? ''}', base: '${j['base'] ?? 'SAR'}', quote: '${j['quote'] ?? 'IDR'}', rate: _number(j['rate']), updatedAt: DateTime.tryParse('${j['updatedAt'] ?? j['updated_at'] ?? ''}') ?? DateTime.now());
}
class CrowdReport {
  const CrowdReport({required this.id, required this.area, required this.level, required this.reportedAt, required this.expiresAt, this.note});
  final String id, area, level;
  final DateTime reportedAt, expiresAt;
  final String? note;
  String get description => note ?? '';
  String get time => '${DateTime.now().difference(reportedAt).inMinutes} menit lalu';
  String get color => level.toLowerCase() == 'lengang' ? 'green' : (level.toLowerCase() == 'padat' ? 'red' : 'orange');
  factory CrowdReport.fromJson(Json j) => CrowdReport(id: '${j['id'] ?? ''}', area: '${j['area'] ?? ''}', level: '${j['level'] ?? ''}', reportedAt: DateTime.tryParse('${j['reportedAt'] ?? j['reported_at'] ?? ''}') ?? DateTime.now(), expiresAt: DateTime.tryParse('${j['expiresAt'] ?? j['expires_at'] ?? ''}') ?? DateTime.now().add(const Duration(minutes: 30)), note: j['note']?.toString());
}
class TravelMember {
  const TravelMember({required this.id, required this.name, required this.status, required this.email});
  final String id, name, status, email;
  factory TravelMember.fromJson(Json j) => TravelMember(id: '${j['id'] ?? ''}', name: '${j['name'] ?? ''}', status: '${j['status'] ?? ''}', email: '${j['email'] ?? ''}');
}

double _number(dynamic value) => value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
