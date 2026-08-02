import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_service.dart';
import '../widgets/forms.dart';

class TripsScreen extends StatelessWidget {
  final AppService service; final ValueChanged<Trip> onOpenTrip;
  const TripsScreen({super.key,required this.service,required this.onOpenTrip});

  Future<void> form(BuildContext c,[Trip? trip]) async{
    final r=await showModalBottomSheet<Trip>(context:c,isScrollControlled:true,
      builder:(_)=>TripFormSheet(trip:trip,defaultCurrency:service.settings.defaultCurrency));
    if(r==null)return;trip==null?await service.addTrip(r):await service.updateTrip(r);
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Trips')),
    floatingActionButton:FloatingActionButton.extended(onPressed:()=>form(context),icon:const Icon(Icons.add),label:const Text('New trip')),
    body:service.sortedTrips.isEmpty?const Center(child:Text('No trips yet.')):ListView(
      padding:const EdgeInsets.fromLTRB(16,8,16,100),
      children:service.sortedTrips.map((t)=>Card(child:ListTile(
        onTap:()=>onOpenTrip(t),leading:const CircleAvatar(child:Icon(Icons.flight)),
        title:Text(t.name),subtitle:Text('${t.city}, ${t.country}\n${t.durationDays} days'),
        isThreeLine:true,trailing:PopupMenuButton<String>(onSelected:(v)async{
          if(v=='open')onOpenTrip(t);if(v=='edit')await form(context,t);
          if(v=='delete')await service.deleteTrip(t.id);},
          itemBuilder:(_)=>const[
            PopupMenuItem(value:'open',child:Text('Open')),
            PopupMenuItem(value:'edit',child:Text('Edit')),
            PopupMenuItem(value:'delete',child:Text('Delete'))])))).toList()));
}
