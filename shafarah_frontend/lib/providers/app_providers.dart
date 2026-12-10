import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/app_models.dart';
import '../repositories/repositories.dart';
import '../services/location_socket.dart';

enum LoadState { idle, loading, loaded, error }
class ThemeProvider extends ChangeNotifier {
  ThemeMode mode=ThemeMode.light;
  void setDark(bool value){mode=value?ThemeMode.dark:ThemeMode.light;notifyListeners();}
}
class AuthProvider extends ChangeNotifier {
  AuthProvider(this.repo); final AuthRepository repo;
  User? user; LoadState state=LoadState.idle; String? error;
  bool get authenticated=>user!=null;
  Future<String?> get accessToken => repo is ApiAuthRepository ? (repo as ApiAuthRepository).store.access() : Future.value('mock-access');
  Future<void> restoreSession() async { state=LoadState.loading; notifyListeners(); try{user=await repo.restore();state=LoadState.loaded;}catch(e){error=_msg(e);state=LoadState.error;}notifyListeners();}
  Future<bool> login(String e,String p) async {state=LoadState.loading;error=null;notifyListeners();try{user=(await repo.login(e,p)).user;state=LoadState.loaded;notifyListeners();return true;}catch(e){error=_msg(e);state=LoadState.error;notifyListeners();return false;}}
  Future<bool> register(String n,String e,String phone,String p) async {state=LoadState.loading;error=null;notifyListeners();try{user=(await repo.register(n,e,phone,p)).user;state=LoadState.loaded;notifyListeners();return true;}catch(e){error=_msg(e);state=LoadState.error;notifyListeners();return false;}}
  Future<void> forgot(String e) async {try{await repo.forgotPassword(e);}catch(e){error=_msg(e);notifyListeners();}}
  Future<void> logout() async {await repo.logout();user=null;notifyListeners();}
}
class TravelProvider extends ChangeNotifier {
  TravelProvider(this.repos); final RepositoryBundle repos;
  LoadState state=LoadState.idle; String? error;
  List<ItineraryItem> itinerary=[]; List<TrainSchedule> trains=[]; List<Hotel> hotels=[]; List<TravelDocument> documents=[]; List<ManasikStep> manasik=[];
  Future<void> loadAll() async {state=LoadState.loading;error=null;notifyListeners();try{final results=await Future.wait([repos.travel.itinerary(),repos.travel.trains(),repos.travel.hotels(),repos.travel.documents(),repos.travel.manasik()]);itinerary=results[0] as List<ItineraryItem>;trains=results[1] as List<TrainSchedule>;hotels=results[2] as List<Hotel>;documents=results[3] as List<TravelDocument>;manasik=results[4] as List<ManasikStep>;state=LoadState.loaded;}catch(e){error=_msg(e);state=LoadState.error;}notifyListeners();}
  Future<void> refresh() => loadAll();
  Future<void> addAgenda(ItineraryItem i) async {try{await repos.travel.addItinerary(i);await loadAll();}catch(e){error=_msg(e);notifyListeners();}}
  Future<void> deleteAgenda(String id) async {try{await repos.travel.deleteItinerary(id);await loadAll();}catch(e){error=_msg(e);notifyListeners();}}
}
class FinanceProvider extends ChangeNotifier {
  FinanceProvider(this.repos); final RepositoryBundle repos;
  LoadState state=LoadState.idle;String? error;List<Budget> budgets=[];List<Expense> expenses=[];ExchangeRate? rate;
  double get totalBudget=>budgets.fold(0,(s,b)=>s+b.amount);
  double get totalSpent=>expenses.fold(0,(s,e)=>s+e.amount);
  double get remaining=>totalBudget-totalSpent;
  Future<void> load() async {state=LoadState.loading;error=null;notifyListeners();try{final r=await Future.wait([repos.finance.budgets(),repos.finance.expenses(),repos.finance.exchangeRate()]);budgets=r[0] as List<Budget>;expenses=r[1] as List<Expense>;rate=r[2] as ExchangeRate;state=LoadState.loaded;}catch(e){error=_msg(e);state=LoadState.error;}notifyListeners();}
  Future<void> add(Expense e) async {try{await repos.finance.addExpense(e);await load();}catch(e){error=_msg(e);notifyListeners();}}
  Future<void> delete(String id) async {try{await repos.finance.deleteExpense(id);await load();}catch(e){error=_msg(e);notifyListeners();}}
}
class CrowdProvider extends ChangeNotifier {
  CrowdProvider(this.repo);final CrowdRepository repo;LoadState state=LoadState.idle;String? error;List<CrowdReport> reports=[];
  Future<void> load() async {state=LoadState.loading;notifyListeners();try{reports=await repo.reports();state=LoadState.loaded;error=null;}catch(e){state=LoadState.error;error=_msg(e);}notifyListeners();}
  Future<void> submit(String a,String l,String? n) async {try{await repo.create(area:a,level:l,note:n);await load();}catch(e){error=_msg(e);notifyListeners();}}
}
class FamilyProvider extends ChangeNotifier {
  FamilyProvider(this.repos,this.socket);final RepositoryBundle repos;final LocationSocket socket;
  List<TravelMember> members=[];final Map<String,Map<String,dynamic>> liveLocations={};LoadState state=LoadState.idle;String? error;bool sharing=false;String journeyId='mock-journey';
  Future<void> load() async {state=LoadState.loading;notifyListeners();try{journeyId=await repos.family.currentJourney();members=await repos.family.members();state=LoadState.loaded;error=null;}catch(e){state=LoadState.error;error=_msg(e);}notifyListeners();}
  StreamSubscription<Position>? _positionSubscription;
  Future<bool> startSharing(String token) async {
    try {
      if(repos.family is MockFamilyRepository){sharing=true;notifyListeners();return true;}
      var permission=await Geolocator.checkPermission();
      if(permission==LocationPermission.denied) permission=await Geolocator.requestPermission();
      if(permission==LocationPermission.denied || permission==LocationPermission.deniedForever) throw Exception('Izin lokasi belum diberikan.');
      if(!await Geolocator.isLocationServiceEnabled()) throw Exception('Layanan lokasi perangkat sedang nonaktif.');
      if(repos.family is ApiFamilyRepository){await repos.family.grantConsent(journeyId);socket.connect(token);socket.joinJourney(journeyId);socket.onLocation((data){liveLocations['${data['userId']}']=data;notifyListeners();});socket.onSnapshot((items){for(final item in items){liveLocations['${item['userId']}']=item;}notifyListeners();});}
      sharing=true;notifyListeners();
      await _positionSubscription?.cancel();
      _positionSubscription=Geolocator.getPositionStream(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high,distanceFilter:10)).listen((p){if(sharing)socket.share(journeyId:journeyId,latitude:p.latitude,longitude:p.longitude,accuracy:p.accuracy);});
      return true;
    }catch(e){error=_msg(e);sharing=false;notifyListeners();return false;}
  }
  Future<void> stopSharing() async {sharing=false;await _positionSubscription?.cancel();_positionSubscription=null;if(repos.family is ApiFamilyRepository){socket.stop(journeyId);await repos.family.stopSharing();socket.disconnect();}liveLocations.clear();notifyListeners();}
}
String _msg(Object e) => e.toString().replaceFirst('Exception: ','');
