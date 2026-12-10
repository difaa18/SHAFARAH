import 'dart:math';
import '../core/app_config.dart';
import '../models/app_models.dart';
import '../services/api_client.dart';
import '../services/secure_token_store.dart';

class AuthResult { const AuthResult(this.user, this.accessToken, this.refreshToken); final User user; final String accessToken, refreshToken; }

class RepositoryBundle {
  RepositoryBundle({required this.auth, required this.travel, required this.finance, required this.crowd, required this.family});
  final AuthRepository auth;
  final TravelRepository travel;
  final FinanceRepository finance;
  final CrowdRepository crowd;
  final FamilyRepository family;
  factory RepositoryBundle.create({required AppConfig config, required ApiClient api, required SecureTokenStore tokenStore}) {
    return RepositoryBundle(
      auth: config.useMock ? MockAuthRepository(tokenStore) : ApiAuthRepository(api, tokenStore),
      travel: config.useMock ? MockTravelRepository() : ApiTravelRepository(api),
      finance: config.useMock ? MockFinanceRepository() : ApiFinanceRepository(api),
      crowd: config.useMock ? MockCrowdRepository() : ApiCrowdRepository(api),
      family: config.useMock ? MockFamilyRepository() : ApiFamilyRepository(api),
    );
  }
}
abstract class AuthRepository {
  Future<AuthResult> login(String email, String password);
  Future<AuthResult> register(String name, String email, String phone, String password);
  Future<void> forgotPassword(String email);
  Future<User?> restore();
  Future<void> logout();
}
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this.api, this.store);
  final ApiClient api; final SecureTokenStore store;
  Future<AuthResult> _save(dynamic d) async {
    final token = '${d['token'] ?? d['accessToken'] ?? ''}';
    if (token.isEmpty) throw Exception('Server tidak mengirim token autentikasi.');
    final r = AuthResult(User.fromJson(Map<String,dynamic>.from(d['user'])), token, '');
    await store.save(access: r.accessToken, refresh: '');
    return r;
  }
  @override Future<AuthResult> login(String e,String p) async => _save(await api.post('/api/auth/login',data:{'email':e,'password':p}));
  @override Future<AuthResult> register(String n,String e,String ph,String p) async => _save(await api.post('/api/auth/register',data:{'name':n,'email':e,'phone':ph,'password':p}));
  @override Future<void> forgotPassword(String e) async { await api.post('/api/auth/forgot-password',data:{'email':e}); }
  @override Future<User?> restore() async { if(await store.access()==null) return null; final d=await api.get('/api/auth/me'); final user=d is Map && d['user'] is Map ? d['user'] : d; return user == null ? null : User.fromJson(Map<String,dynamic>.from(user)); }
  @override Future<void> logout() async { await store.clear(); }
}
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this.store); final SecureTokenStore store;
  User? _user;
  @override Future<AuthResult> login(String e,String p) async {
    await Future<void>.delayed(const Duration(milliseconds:350));
    if(!e.contains('@') || p.length<6) throw Exception('Email atau password tidak valid.');
    _user=User(id:'demo-user',name:'Pengguna SHAFARAH',email:e,phone:'08123456789');
    await store.save(access:'mock-access',refresh:'mock-refresh');
    return AuthResult(_user!,'mock-access','mock-refresh');
  }
  @override Future<AuthResult> register(String n,String e,String ph,String p) async {
    if(n.trim().isEmpty || !e.contains('@') || p.length<6) throw Exception('Periksa kembali data pendaftaran.');
    _user=User(id:'demo-user',name:n,email:e,phone:ph);
    await store.save(access:'mock-access',refresh:'mock-refresh');
    return AuthResult(_user!,'mock-access','mock-refresh');
  }
  @override Future<void> forgotPassword(String e) async {}
  @override Future<User?> restore() async => await store.access() == null ? null : (_user ?? const User(id:'demo-user',name:'Pengguna SHAFARAH',email:'demo@shafarah.local'));
  @override Future<void> logout() async { _user=null; await store.clear(); }
}

abstract class TravelRepository {
  Future<List<ItineraryItem>> itinerary();
  Future<ItineraryItem> addItinerary(ItineraryItem item);
  Future<void> deleteItinerary(String id);
  Future<List<TrainSchedule>> trains({String? from,String? to,String? date});
  Future<List<Hotel>> hotels({String? city});
  Future<List<TravelDocument>> documents();
  Future<List<ManasikStep>> manasik();
}
class ApiTravelRepository implements TravelRepository {
  ApiTravelRepository(this.api); final ApiClient api;
  @override Future<List<ItineraryItem>> itinerary() async => _list(await api.get('/api/itineraries'),ItineraryItem.fromJson);
  @override Future<ItineraryItem> addItinerary(ItineraryItem i) async => ItineraryItem.fromJson(Map<String,dynamic>.from(await api.post('/api/itineraries',data:{'title':i.title,'description':i.description,'location':i.place,'start_at':i.startsAt.toIso8601String(),'status':i.status})));
  @override Future<void> deleteItinerary(String id) async { await api.delete('/api/itineraries/$id'); }
  @override Future<List<TrainSchedule>> trains({String? from,String? to,String? date}) async => _list(await api.get('/api/explore/trains',query:{'from':from,'to':to,'date':date}),TrainSchedule.fromJson);
  @override Future<List<Hotel>> hotels({String? city}) async => _list(await api.get('/api/explore/hotels',query:{'city':city}),Hotel.fromJson);
  @override Future<List<TravelDocument>> documents() async => _list(await api.get('/api/documents'),TravelDocument.fromJson);
  @override Future<List<ManasikStep>> manasik() async => _list(await api.get('/api/manasik-progress'),ManasikStep.fromJson);
}
class MockTravelRepository implements TravelRepository {
  final _agenda=<ItineraryItem>[
    ItineraryItem(id:'it-1',title:'Persiapan keberangkatan',place:'Bandara Internasional',startsAt:DateTime.now().add(const Duration(days:30)),status:'planned'),
    ItineraryItem(id:'it-2',title:'Tiba di Jeddah',place:'King Abdulaziz Airport',startsAt:DateTime.now().add(const Duration(days:30,hours:6)),status:'planned'),
  ];
  @override Future<List<ItineraryItem>> itinerary() async => List.of(_agenda);
  @override Future<ItineraryItem> addItinerary(ItineraryItem i) async { _agenda.add(i); return i; }
  @override Future<void> deleteItinerary(String id) async => _agenda.removeWhere((e)=>e.id==id);
  @override Future<List<TrainSchedule>> trains({String? from,String? to,String? date}) async => [
    TrainSchedule(id:'tr-1',operatorName:'Haramain High Speed Railway',from:'Makkah',to:'Madinah',departureAt:DateTime.now().add(const Duration(days:1,hours:8)),arrivalAt:DateTime.now().add(const Duration(days:1,hours:10)),priceSar:180),
    TrainSchedule(id:'tr-2',operatorName:'Haramain High Speed Railway',from:'Madinah',to:'Makkah',departureAt:DateTime.now().add(const Duration(days:2,hours:13)),arrivalAt:DateTime.now().add(const Duration(days:2,hours:15)),priceSar:175),
  ].where((e)=>(from==null||from.isEmpty||e.from.toLowerCase().contains(from.toLowerCase()))&&(to==null||to.isEmpty||e.to.toLowerCase().contains(to.toLowerCase()))).toList();
  @override Future<List<Hotel>> hotels({String? city}) async => [
    const Hotel(id:'ht-1',name:'Al Safwah Royale Orchid',city:'Makkah',latitude:21.4182,longitude:39.8257,pricePerNightSar:620,rating:4.4,distanceKm:.2),
    const Hotel(id:'ht-2',name:'Anwar Al Madinah Mövenpick',city:'Madinah',latitude:24.4672,longitude:39.6111,pricePerNightSar:540,rating:4.5,distanceKm:.3),
  ].where((e)=>city==null||city.isEmpty||e.city.toLowerCase().contains(city.toLowerCase())).toList();
  @override Future<List<TravelDocument>> documents() async => const [TravelDocument(id:'d1',title:'Paspor',status:'ready'),TravelDocument(id:'d2',title:'Visa Umrah',status:'pending'),TravelDocument(id:'d3',title:'Tiket pesawat',status:'ready'),TravelDocument(id:'d4',title:'Bukti akomodasi',status:'pending')];
  @override Future<List<ManasikStep>> manasik() async => const [ManasikStep(id:'m1',title:'Ihram dan niat',description:'Memulai ihram dari miqat.',order:1),ManasikStep(id:'m2',title:'Tawaf',description:'Mengelilingi Ka’bah tujuh putaran.',order:2),ManasikStep(id:'m3',title:'Sa’i',description:'Berjalan antara Safa dan Marwah.',order:3),ManasikStep(id:'m4',title:'Tahallul',description:'Memotong atau mencukur rambut.',order:4)];
}
class ApiFinanceRepository implements FinanceRepository {
  ApiFinanceRepository(this.api); final ApiClient api;
  @override Future<List<Budget>> budgets() async => _list(await api.get('/api/budgets'),Budget.fromJson);
  @override Future<List<Expense>> expenses() async => _list(await api.get('/api/expenses'),Expense.fromJson);
  @override Future<Expense> addExpense(Expense e) async => Expense.fromJson(Map<String,dynamic>.from(await api.post('/api/expenses',data:e.toJson())));
  @override Future<Expense> updateExpense(Expense e) async => Expense.fromJson(Map<String,dynamic>.from(await api.put('/api/expenses/${e.id}',data:e.toJson())));
  @override Future<void> deleteExpense(String id) async { await api.delete('/api/expenses/$id'); }
  @override Future<ExchangeRate> exchangeRate() async => ExchangeRate.fromJson(Map<String,dynamic>.from(await api.get('/api/exchange-rates/latest')));
}
abstract class FinanceRepository {
  Future<List<Budget>> budgets(); Future<List<Expense>> expenses(); Future<Expense> addExpense(Expense e); Future<Expense> updateExpense(Expense e); Future<void> deleteExpense(String id); Future<ExchangeRate> exchangeRate();
}
class MockFinanceRepository implements FinanceRepository {
  final _expenses=<Expense>[
    Expense(id:'e1',title:'Tiket pesawat',category:'transportasi',amount:4500000,date:DateTime.now()),
    Expense(id:'e2',title:'Reservasi akomodasi',category:'akomodasi',amount:3000000,date:DateTime.now()),
    Expense(id:'e3',title:'Perlengkapan ibadah',category:'lain-lain',amount:1000000,date:DateTime.now()),
  ];
  @override Future<List<Budget>> budgets() async {
    const caps={'transportasi':8000000.0,'akomodasi':10000000.0,'makan':3000000.0,'oleh-oleh':3000000.0,'lain-lain':6000000.0};
    return caps.entries.map((e)=>Budget(id:e.key,category:e.key,amount:e.value,spent:_expenses.where((x)=>x.category==e.key).fold(0.0,(s,x)=>s+x.amount))).toList();
  }
  @override Future<List<Expense>> expenses() async => List.of(_expenses);
  @override Future<Expense> addExpense(Expense e) async { _expenses.add(e); return e; }
  @override Future<Expense> updateExpense(Expense e) async { final i=_expenses.indexWhere((x)=>x.id==e.id); if(i>=0)_expenses[i]=e; return e; }
  @override Future<void> deleteExpense(String id) async => _expenses.removeWhere((e)=>e.id==id);
  @override Future<ExchangeRate> exchangeRate() async => ExchangeRate(id:'fx-1',base:'SAR',quote:'IDR',rate:4250,updatedAt:DateTime.now());
}
abstract class CrowdRepository { Future<List<CrowdReport>> reports(); Future<CrowdReport> create({required String area,required String level,String? note}); }
class ApiCrowdRepository implements CrowdRepository {
  ApiCrowdRepository(this.api); final ApiClient api;
  @override Future<List<CrowdReport>> reports() async => _list(await api.get('/api/crowd-reports'),CrowdReport.fromJson);
  @override Future<CrowdReport> create({required String area,required String level,String? note}) async => CrowdReport.fromJson(Map<String,dynamic>.from(await api.post('/api/crowd-reports',data:{'area':area,'level':level,'note':note})));
}
class MockCrowdRepository implements CrowdRepository {
  final _reports=<CrowdReport>[];
  @override Future<List<CrowdReport>> reports() async {
    if(_reports.isEmpty) {
      final now=DateTime.now();
      _reports.addAll([CrowdReport(id:'cr1',area:'Mataf',level:'sedang',reportedAt:now.subtract(const Duration(minutes:8)),expiresAt:now.add(const Duration(minutes:22)),note:'Arus cukup ramai.'),CrowdReport(id:'cr2',area:'Sa’i',level:'lengang',reportedAt:now.subtract(const Duration(minutes:5)),expiresAt:now.add(const Duration(minutes:25)))]);
    }
    return _reports.where((e)=>e.expiresAt.isAfter(DateTime.now())).toList();
  }
  @override Future<CrowdReport> create({required String area,required String level,String? note}) async {
    final now=DateTime.now(); final r=CrowdReport(id:'cr-${Random().nextInt(999999)}',area:area,level:level,reportedAt:now,expiresAt:now.add(const Duration(minutes:30)),note:note); _reports.insert(0,r); return r;
  }
}
abstract class FamilyRepository { Future<String> currentJourney(); Future<List<TravelMember>> members(); Future<void> invite(String contact); Future<void> grantConsent(String journeyId); Future<void> stopSharing(); }
class ApiFamilyRepository implements FamilyRepository {
  ApiFamilyRepository(this.api); final ApiClient api;
  @override Future<String> currentJourney() async => '${(await api.get('/api/travel/current'))['id']}';
  @override Future<List<TravelMember>> members() async => _list(await api.get('/api/travel/members'),TravelMember.fromJson);
  @override Future<void> invite(String c) async { await api.post('/api/travel/invitations',data:{'contact':c}); }
  @override Future<void> grantConsent(String j) async { await api.post('/api/location/consent',data:{'journeyId':j}); }
  @override Future<void> stopSharing() async { await api.post('/api/location/stop'); }
}
class MockFamilyRepository implements FamilyRepository {
  @override Future<String> currentJourney() async => 'mock-journey';
  @override Future<List<TravelMember>> members() async => const [TravelMember(id:'u2',name:'Anggota keluarga',status:'active',email:'keluarga@example.com'),TravelMember(id:'u3',name:'Teman perjalanan',status:'active',email:'teman@example.com')];
  @override Future<void> invite(String c) async {}
  @override Future<void> grantConsent(String j) async {}
  @override Future<void> stopSharing() async {}
}

List<T> _list<T>(dynamic data,T Function(Json) parse) {
  final raw = data is List ? data : (data is Map ? (data['items'] as List? ?? const []) : const []);
  return raw.map((e)=>parse(Map<String,dynamic>.from(e as Map))).toList();
}
