import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class AppService extends ChangeNotifier {
  static const _trips='trevora_trips';
  static const _plans='trevora_plans';
  static const _expenses='trevora_expenses';
  static const _packing='trevora_packing';
  static const _settings='trevora_settings';

  List<Trip> trips=[];
  List<ItineraryItem> itinerary=[];
  List<Expense> expenses=[];
  List<PackingItem> packingItems=[];
  AppSettings settings=const AppSettings();
  bool loaded=false;

  Future<void> load() async {
    final p=await SharedPreferences.getInstance();
    trips=_decode(p.getString(_trips),Trip.fromJson);
    itinerary=_decode(p.getString(_plans),ItineraryItem.fromJson);
    expenses=_decode(p.getString(_expenses),Expense.fromJson);
    packingItems=_decode(p.getString(_packing),PackingItem.fromJson);
    final s=p.getString(_settings);
    if(s!=null){
      try{settings=AppSettings.fromJson(Map<String,dynamic>.from(jsonDecode(s)));}
      catch(_){settings=const AppSettings();}
    }
    loaded=true; notifyListeners();
  }

  List<T> _decode<T>(String? raw,T Function(Map<String,dynamic>) f){
    if(raw==null||raw.isEmpty)return [];
    try{return (jsonDecode(raw) as List)
      .map((e)=>f(Map<String,dynamic>.from(e))).toList();}
    catch(_){return [];}
  }

  Future<void> _save() async {
    final p=await SharedPreferences.getInstance();
    await p.setString(_trips,jsonEncode(trips.map((e)=>e.toJson()).toList()));
    await p.setString(_plans,jsonEncode(itinerary.map((e)=>e.toJson()).toList()));
    await p.setString(_expenses,jsonEncode(expenses.map((e)=>e.toJson()).toList()));
    await p.setString(_packing,jsonEncode(packingItems.map((e)=>e.toJson()).toList()));
    await p.setString(_settings,jsonEncode(settings.toJson()));
  }

  Future<void> addTrip(Trip v) async {trips=[...trips,v];await _save();notifyListeners();}
  Future<void> updateTrip(Trip v) async {trips=trips.map((e)=>e.id==v.id?v:e).toList();await _save();notifyListeners();}
  Future<void> deleteTrip(String id) async {
    trips=trips.where((e)=>e.id!=id).toList();
    itinerary=itinerary.where((e)=>e.tripId!=id).toList();
    expenses=expenses.where((e)=>e.tripId!=id).toList();
    packingItems=packingItems.where((e)=>e.tripId!=id).toList();
    await _save();notifyListeners();
  }

  Future<void> addPlan(ItineraryItem v) async {itinerary=[...itinerary,v];await _save();notifyListeners();}
  Future<void> updatePlan(ItineraryItem v) async {itinerary=itinerary.map((e)=>e.id==v.id?v:e).toList();await _save();notifyListeners();}
  Future<void> togglePlan(String id) async {
    itinerary=itinerary.map((e)=>e.id==id?e.copyWith(isCompleted:!e.isCompleted):e).toList();
    await _save();notifyListeners();
  }
  Future<void> deletePlan(String id) async {itinerary=itinerary.where((e)=>e.id!=id).toList();await _save();notifyListeners();}

  Future<void> addExpense(Expense v) async {expenses=[...expenses,v];await _save();notifyListeners();}
  Future<void> updateExpense(Expense v) async {expenses=expenses.map((e)=>e.id==v.id?v:e).toList();await _save();notifyListeners();}
  Future<void> deleteExpense(String id) async {expenses=expenses.where((e)=>e.id!=id).toList();await _save();notifyListeners();}

  Future<void> addPacking(PackingItem v) async {packingItems=[...packingItems,v];await _save();notifyListeners();}
  Future<void> updatePacking(PackingItem v) async {packingItems=packingItems.map((e)=>e.id==v.id?v:e).toList();await _save();notifyListeners();}
  Future<void> togglePacking(String id) async {
    packingItems=packingItems.map((e)=>e.id==id?e.copyWith(isPacked:!e.isPacked):e).toList();
    await _save();notifyListeners();
  }
  Future<void> deletePacking(String id) async {packingItems=packingItems.where((e)=>e.id!=id).toList();await _save();notifyListeners();}

  Future<void> updateSettings(AppSettings v) async {settings=v;await _save();notifyListeners();}
  Future<void> clearAll() async {
    trips=[];itinerary=[];expenses=[];packingItems=[];settings=const AppSettings();
    final p=await SharedPreferences.getInstance();await p.clear();notifyListeners();
  }

  List<Trip> get sortedTrips=>[...trips]..sort((a,b)=>a.startDate.compareTo(b.startDate));
  List<ItineraryItem> plansFor(String id)=>itinerary.where((e)=>e.tripId==id).toList()..sort((a,b)=>a.dateTime.compareTo(b.dateTime));
  List<Expense> expensesFor(String id)=>expenses.where((e)=>e.tripId==id).toList()..sort((a,b)=>b.date.compareTo(a.date));
  List<PackingItem> packingFor(String id)=>packingItems.where((e)=>e.tripId==id).toList();
  double spentFor(String id)=>expenses.where((e)=>e.tripId==id).fold(0,(s,e)=>s+e.amount);
}
