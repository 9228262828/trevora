import 'package:flutter/material.dart';

enum TripType { leisure, business, family, solo, adventure }
enum ExpenseCategory { transport, hotel, food, shopping, activities, other }
enum PackingCategory { clothes, documents, electronics, toiletries, medicine, other }

class Trip {
  final String id, name, country, city, currency, notes;
  final DateTime startDate, endDate, createdAt;
  final TripType type;
  final int travelers;
  final double budget;

  const Trip({
    required this.id, required this.name, required this.country,
    required this.city, required this.currency, required this.notes,
    required this.startDate, required this.endDate, required this.createdAt,
    required this.type, required this.travelers, required this.budget,
  });

  int get durationDays => endDate.difference(startDate).inDays + 1;

  Trip copyWith({
    String? name, String? country, String? city, String? currency,
    String? notes, DateTime? startDate, DateTime? endDate,
    TripType? type, int? travelers, double? budget,
  }) => Trip(
    id: id, name: name ?? this.name, country: country ?? this.country,
    city: city ?? this.city, currency: currency ?? this.currency,
    notes: notes ?? this.notes, startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate, createdAt: createdAt,
    type: type ?? this.type, travelers: travelers ?? this.travelers,
    budget: budget ?? this.budget,
  );

  Map<String,dynamic> toJson() => {
    'id':id,'name':name,'country':country,'city':city,'currency':currency,
    'notes':notes,'startDate':startDate.toIso8601String(),
    'endDate':endDate.toIso8601String(),'createdAt':createdAt.toIso8601String(),
    'type':type.name,'travelers':travelers,'budget':budget,
  };

  factory Trip.fromJson(Map<String,dynamic> j) => Trip(
    id:j['id'], name:j['name'], country:j['country'] ?? '',
    city:j['city'] ?? '', currency:j['currency'] ?? 'USD',
    notes:j['notes'] ?? '', startDate:DateTime.parse(j['startDate']),
    endDate:DateTime.parse(j['endDate']), createdAt:DateTime.parse(j['createdAt']),
    type:TripType.values.firstWhere((e)=>e.name==j['type'],orElse:()=>TripType.leisure),
    travelers:(j['travelers'] as num?)?.toInt() ?? 1,
    budget:(j['budget'] as num?)?.toDouble() ?? 0,
  );
}

class ItineraryItem {
  final String id, tripId, title, location, notes;
  final DateTime dateTime;
  final bool isCompleted;
  const ItineraryItem({
    required this.id, required this.tripId, required this.title,
    required this.location, required this.notes, required this.dateTime,
    required this.isCompleted,
  });

  ItineraryItem copyWith({
    String? title, String? location, String? notes,
    DateTime? dateTime, bool? isCompleted,
  }) => ItineraryItem(
    id:id, tripId:tripId, title:title ?? this.title,
    location:location ?? this.location, notes:notes ?? this.notes,
    dateTime:dateTime ?? this.dateTime,
    isCompleted:isCompleted ?? this.isCompleted,
  );

  Map<String,dynamic> toJson()=> {
    'id':id,'tripId':tripId,'title':title,'location':location,'notes':notes,
    'dateTime':dateTime.toIso8601String(),'isCompleted':isCompleted,
  };

  factory ItineraryItem.fromJson(Map<String,dynamic> j)=>ItineraryItem(
    id:j['id'],tripId:j['tripId'],title:j['title'],location:j['location'] ?? '',
    notes:j['notes'] ?? '',dateTime:DateTime.parse(j['dateTime']),
    isCompleted:j['isCompleted'] ?? false,
  );
}

class Expense {
  final String id, tripId, title, notes;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  const Expense({
    required this.id, required this.tripId, required this.title,
    required this.notes, required this.amount, required this.category,
    required this.date,
  });

  Expense copyWith({
    String? title,String? notes,double? amount,
    ExpenseCategory? category,DateTime? date,
  })=>Expense(
    id:id,tripId:tripId,title:title ?? this.title,notes:notes ?? this.notes,
    amount:amount ?? this.amount,category:category ?? this.category,
    date:date ?? this.date,
  );

  Map<String,dynamic> toJson()=> {
    'id':id,'tripId':tripId,'title':title,'notes':notes,'amount':amount,
    'category':category.name,'date':date.toIso8601String(),
  };

  factory Expense.fromJson(Map<String,dynamic> j)=>Expense(
    id:j['id'],tripId:j['tripId'],title:j['title'],notes:j['notes'] ?? '',
    amount:(j['amount'] as num).toDouble(),
    category:ExpenseCategory.values.firstWhere(
      (e)=>e.name==j['category'],orElse:()=>ExpenseCategory.other),
    date:DateTime.parse(j['date']),
  );
}

class PackingItem {
  final String id, tripId, name;
  final PackingCategory category;
  final int quantity;
  final bool isPacked;
  const PackingItem({
    required this.id,required this.tripId,required this.name,
    required this.category,required this.quantity,required this.isPacked,
  });

  PackingItem copyWith({
    String? name,PackingCategory? category,int? quantity,bool? isPacked,
  })=>PackingItem(
    id:id,tripId:tripId,name:name ?? this.name,
    category:category ?? this.category,quantity:quantity ?? this.quantity,
    isPacked:isPacked ?? this.isPacked,
  );

  Map<String,dynamic> toJson()=> {
    'id':id,'tripId':tripId,'name':name,'category':category.name,
    'quantity':quantity,'isPacked':isPacked,
  };

  factory PackingItem.fromJson(Map<String,dynamic> j)=>PackingItem(
    id:j['id'],tripId:j['tripId'],name:j['name'],
    category:PackingCategory.values.firstWhere(
      (e)=>e.name==j['category'],orElse:()=>PackingCategory.other),
    quantity:(j['quantity'] as num?)?.toInt() ?? 1,
    isPacked:j['isPacked'] ?? false,
  );
}

class AppSettings {
  final ThemeMode themeMode;
  final String defaultCurrency;
  const AppSettings({
    this.themeMode=ThemeMode.system,this.defaultCurrency='USD',
  });

  AppSettings copyWith({ThemeMode? themeMode,String? defaultCurrency}) =>
    AppSettings(
      themeMode:themeMode ?? this.themeMode,
      defaultCurrency:defaultCurrency ?? this.defaultCurrency,
    );

  Map<String,dynamic> toJson()=> {
    'themeMode':themeMode.name,'defaultCurrency':defaultCurrency,
  };

  factory AppSettings.fromJson(Map<String,dynamic> j)=>AppSettings(
    themeMode:ThemeMode.values.firstWhere(
      (e)=>e.name==(j['themeMode'] ?? 'system'),
      orElse:()=>ThemeMode.system),
    defaultCurrency:j['defaultCurrency'] ?? 'USD',
  );
}
