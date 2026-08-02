import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/app_service.dart';

class SettingsScreen extends StatelessWidget {
  final AppService service;

  const SettingsScreen({super.key, required this.service});

  Future<void> clear(BuildContext c) async {
    final ok = await showDialog<bool>(context: c, builder: (_) =>
        AlertDialog(
            title: const Text('Clear all data?'),
            content: const Text('This permanently deletes all trip data.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false),
                  child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(c, true),
                  child: const Text('Clear'))
            ])) ?? false;
    if (ok) await service.clearAll();
  }

  void legal(BuildContext c, String title, List<String> sections) =>
      Navigator.push(c, MaterialPageRoute(builder: (_) =>
          Scaffold(
              appBar: AppBar(title: Text(title)),
              body: ListView(padding: const EdgeInsets.all(16),
                  children: sections.map((s) {
                    final p = s.split('||');
                    return ExpansionTile(title: Text(p[0]),
                        childrenPadding: const EdgeInsets.all(16),
                        children: [Text(p[1])]);
                  }).toList()))));
          @override Widget build(BuildContext c)

  {

  final s = service.settings;

  return

  Scaffold

  (

  appBar:AppBar(title:const Text('Settings')),body:ListView(
  padding:const EdgeInsets.all(16),children:[
  DropdownButtonFormField<ThemeMode>(initialValue:s.themeMode,decoration:deco('Theme'),
  items:const[DropdownMenuItem(value:ThemeMode.system,child:Text('System')),DropdownMenuItem(value:ThemeMode.light,child:Text('Light')),
  DropdownMenuItem(value:ThemeMode.dark,child:Text('Dark'))],
  onChanged:(v){if(v!=null)service.updateSettings(s.copyWith(themeMode:v));}),
  const SizedBox(height:12),
  DropdownButtonFormField<String>(initialValue:s.defaultCurrency,decoration:deco('Default currency'),
  items:['USD','EUR','GBP','EGP','AED','SAR'].map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),
  onChanged:(v){if(v!=null)service.updateSettings(s.copyWith(defaultCurrency:v));}),
  const Divider(),
  ListTile(leading:const Icon(Icons.privacy_tip_outlined),title:const Text('Privacy Policy'),onTap:()=>legal(c,'Privacy Policy',const[
  'Overview||Trevora is an offline-first travel planning app.','Stored data||Trips, itineraries, expenses, packing lists, and preferences may be stored locally.',
  'Accounts||No account is required for core features.','Sharing||Trevora does not sell personal information.',
  'Deletion||Use Clear All Data to remove local information.','Security||No storage method can be guaranteed completely secure.'])),
  ListTile(leading:const Icon(Icons.description_outlined),title:const Text('Terms and Conditions'),onTap:()=>legal(c,'Terms and Conditions',const[
  'Acceptance||By using Trevora, you agree to these terms.','Purpose||The app provides planning, itinerary, budget, and packing tools.',
  'Responsibility||You must verify bookings, travel documents, safety guidance, and local requirements.',
  'No guarantee||Travel schedules, prices, and availability may change.','Liability||The app is provided as available to the maximum extent permitted by law.'])),
  ListTile(leading:Icon(Icons.delete_forever_outlined,color:Theme.of(c).colorScheme.error),
  title:Text('Clear all data',style:TextStyle(color:Theme.of(c).colorScheme.error)),onTap:()=>clear(c)

  )

  ]

  )

  );
}

InputDecoration deco(String l) =>
    InputDecoration(labelText: l, border: const OutlineInputBorder());}
