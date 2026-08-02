import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_service.dart';
import '../widgets/forms.dart';

class TripHubScreen extends StatelessWidget{
  final AppService service;final Trip trip;
  const TripHubScreen({super.key,required this.service,required this.trip});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(trip.name)),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${trip.city}, ${trip.country}',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w800)),
        Text('${trip.durationDays} days • ${trip.travelers} travelers'),
        Text('Spent ${trip.currency} ${service.spentFor(trip.id).toStringAsFixed(2)} of ${trip.currency} ${trip.budget.toStringAsFixed(2)}')
      ]))),
      tile(context,Icons.event_note_outlined,'Itinerary',ItineraryScreen(service:service,trip:trip)),
      tile(context,Icons.account_balance_wallet_outlined,'Budget',BudgetScreen(service:service,trip:trip)),
      tile(context,Icons.checklist_outlined,'Packing',PackingScreen(service:service,trip:trip)),
    ]));
  Widget tile(BuildContext c,IconData i,String t,Widget page)=>Card(child:ListTile(
    onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>page)),leading:CircleAvatar(child:Icon(i)),
    title:Text(t),trailing:const Icon(Icons.chevron_right)));
}

class ItineraryScreen extends StatelessWidget{
  final AppService service;final Trip trip;const ItineraryScreen({super.key,required this.service,required this.trip});
  Future<void> form(BuildContext c,[ItineraryItem? i])async{final r=await showModalBottomSheet<ItineraryItem>(
    context:c,isScrollControlled:true,builder:(_)=>ItemFormSheet(trip:trip,kind:'plan',item:i));
    if(r==null)return;i==null?await service.addPlan(r):await service.updatePlan(r);}
  @override Widget build(BuildContext c){final list=service.plansFor(trip.id);return Scaffold(appBar:AppBar(title:Text('${trip.name} itinerary')),
    floatingActionButton:FloatingActionButton(onPressed:()=>form(c),child:const Icon(Icons.add)),
    body:list.isEmpty?const Center(child:Text('No activities yet.')):ListView(padding:const EdgeInsets.all(16),
      children:list.map((i)=>Card(child:ListTile(leading:Checkbox(value:i.isCompleted,onChanged:(_)=>service.togglePlan(i.id)),
        title:Text(i.title),subtitle:Text(i.location),trailing:PopupMenuButton<String>(onSelected:(v)async{
          if(v=='edit')await form(c,i);if(v=='delete')await service.deletePlan(i.id);},
          itemBuilder:(_)=>const[PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])))).toList()));}
}

class BudgetScreen extends StatelessWidget{
  final AppService service;final Trip trip;const BudgetScreen({super.key,required this.service,required this.trip});
  Future<void> form(BuildContext c,[Expense? i])async{final r=await showModalBottomSheet<Expense>(
    context:c,isScrollControlled:true,builder:(_)=>ItemFormSheet(trip:trip,kind:'expense',item:i));
    if(r==null)return;i==null?await service.addExpense(r):await service.updateExpense(r);}
  @override Widget build(BuildContext c){final list=service.expensesFor(trip.id);final spent=service.spentFor(trip.id);
    return Scaffold(appBar:AppBar(title:Text('${trip.name} budget')),
    floatingActionButton:FloatingActionButton(onPressed:()=>form(c),child:const Icon(Icons.add)),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      Card(child:Padding(padding:const EdgeInsets.all(18),child:Text('${trip.currency} ${spent.toStringAsFixed(2)} spent of ${trip.currency} ${trip.budget.toStringAsFixed(2)}',
        style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w800)))),
      ...list.map((i)=>Card(child:ListTile(title:Text(i.title),subtitle:Text(i.category.name),
        trailing:PopupMenuButton<String>(child:Text('${trip.currency} ${i.amount.toStringAsFixed(2)}'),
          onSelected:(v)async{if(v=='edit')await form(c,i);if(v=='delete')await service.deleteExpense(i.id);},
          itemBuilder:(_)=>const[PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))]))))
    ]));}
}

class PackingScreen extends StatelessWidget{
  final AppService service;final Trip trip;const PackingScreen({super.key,required this.service,required this.trip});
  Future<void> form(BuildContext c,[PackingItem? i])async{final r=await showModalBottomSheet<PackingItem>(
    context:c,isScrollControlled:true,builder:(_)=>ItemFormSheet(trip:trip,kind:'packing',item:i));
    if(r==null)return;i==null?await service.addPacking(r):await service.updatePacking(r);}
  @override Widget build(BuildContext c){final list=service.packingFor(trip.id);return Scaffold(appBar:AppBar(title:Text('${trip.name} packing')),
    floatingActionButton:FloatingActionButton(onPressed:()=>form(c),child:const Icon(Icons.add)),
    body:list.isEmpty?const Center(child:Text('Packing list is empty.')):ListView(padding:const EdgeInsets.all(16),
      children:list.map((i)=>Card(child:ListTile(leading:Checkbox(value:i.isPacked,onChanged:(_)=>service.togglePacking(i.id)),
        title:Text(i.name),subtitle:Text('${i.category.name} • Qty ${i.quantity}'),
        trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='edit')await form(c,i);if(v=='delete')await service.deletePacking(i.id);},
          itemBuilder:(_)=>const[PopupMenuItem(value:'edit',child:Text('Edit')),PopupMenuItem(value:'delete',child:Text('Delete'))])))).toList()));}
}
