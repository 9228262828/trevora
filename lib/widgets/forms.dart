import 'package:flutter/material.dart';
import '../models/models.dart';

String _date(DateTime d)=>'${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

class TripFormSheet extends StatefulWidget {
  final Trip? trip; final String defaultCurrency;
  const TripFormSheet({super.key,this.trip,required this.defaultCurrency});
  @override State<TripFormSheet> createState()=>_TripFormSheetState();
}
class _TripFormSheetState extends State<TripFormSheet>{
  final keyForm=GlobalKey<FormState>();
  late String name,country,city,notes,currency;
  late DateTime start,end; late TripType type; late int travelers; late double budget;
  @override void initState(){super.initState();final t=widget.trip;
    name=t?.name??'';country=t?.country??'';city=t?.city??'';notes=t?.notes??'';
    currency=t?.currency??widget.defaultCurrency;start=t?.startDate??DateTime.now();
    end=t?.endDate??DateTime.now().add(const Duration(days:3));
    type=t?.type??TripType.leisure;travelers=t?.travelers??1;budget=t?.budget??0;}
  Future<void> pick(bool isStart) async{
    final v=await showDatePicker(context:context,initialDate:isStart?start:end,
      firstDate:DateTime.now().subtract(const Duration(days:3650)),
      lastDate:DateTime.now().add(const Duration(days:3650)));
    if(!mounted||v==null)return;setState(()=>isStart?start=v:end=v);
  }
  void submit(){if(!(keyForm.currentState?.validate()??false))return;keyForm.currentState!.save();
    final t=widget.trip==null?Trip(id:DateTime.now().microsecondsSinceEpoch.toString(),
      name:name,country:country,city:city,currency:currency,notes:notes,
      startDate:start,endDate:end,createdAt:DateTime.now(),type:type,
      travelers:travelers,budget:budget):widget.trip!.copyWith(name:name,country:country,
      city:city,currency:currency,notes:notes,startDate:start,endDate:end,type:type,
      travelers:travelers,budget:budget);Navigator.pop(context,t);}
  @override Widget build(BuildContext context)=>SafeArea(child:Padding(
    padding:EdgeInsets.fromLTRB(20,8,20,MediaQuery.viewInsetsOf(context).bottom+20),
    child:Form(key:keyForm,child:ListView(shrinkWrap:true,children:[
      Text(widget.trip==null?'Create trip':'Edit trip',style:Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height:16),
      field('Trip name',name,(v)=>name=v,required:true),
      field('Country',country,(v)=>country=v),field('City',city,(v)=>city=v),
      DropdownButtonFormField<TripType>(initialValue:type,decoration:deco('Trip type'),
        items:TripType.values.map((e)=>DropdownMenuItem(value:e,child:Text(e.name))).toList(),
        onChanged:(v)=>setState(()=>type=v??type)),
      Row(children:[Expanded(child:ListTile(title:const Text('Start'),subtitle:Text(_date(start)),onTap:()=>pick(true))),
        Expanded(child:ListTile(title:const Text('End'),subtitle:Text(_date(end)),onTap:()=>pick(false)))]),
      Text('Travelers: $travelers'),Slider(value:travelers.toDouble(),min:1,max:20,divisions:19,onChanged:(v)=>setState(()=>travelers=v.round())),
      TextFormField(initialValue:budget==0?'':budget.toString(),keyboardType:const TextInputType.numberWithOptions(decimal:true),
        decoration:deco('Budget'),onSaved:(v)=>budget=double.tryParse(v?.trim()??'')??0),
      field('Currency',currency,(v)=>currency=v.toUpperCase(),required:true),
      field('Notes',notes,(v)=>notes=v,lines:3),const SizedBox(height:16),
      FilledButton(onPressed:submit,child:const Text('Save'))
    ]))));

  Widget field(String label,String value,void Function(String) save,{bool required=false,int lines=1})=>
    Padding(padding:const EdgeInsets.only(bottom:12),child:TextFormField(
      initialValue:value,minLines:lines,maxLines:lines==1?1:5,decoration:deco(label),
      validator:(v)=>required&&(v==null||v.trim().isEmpty)?'Required':null,
      onSaved:(v)=>save(v?.trim()??'')));
  InputDecoration deco(String label)=>InputDecoration(labelText:label,border:const OutlineInputBorder());
}

class ItemFormSheet extends StatefulWidget {
  final Trip trip; final Object? item; final String kind;
  const ItemFormSheet({super.key,required this.trip,required this.kind,this.item});
  @override State<ItemFormSheet> createState()=>_ItemFormSheetState();
}
class _ItemFormSheetState extends State<ItemFormSheet>{
  final keyForm=GlobalKey<FormState>(); String title='',notes='',location='';
  double amount=0; int quantity=1; DateTime date=DateTime.now();
  ExpenseCategory expenseCategory=ExpenseCategory.other;
  PackingCategory packingCategory=PackingCategory.other;
  @override void initState(){super.initState();final i=widget.item;
    if(i is ItineraryItem){title=i.title;notes=i.notes;location=i.location;date=i.dateTime;}
    if(i is Expense){title=i.title;notes=i.notes;amount=i.amount;date=i.date;expenseCategory=i.category;}
    if(i is PackingItem){title=i.name;quantity=i.quantity;packingCategory=i.category;}}
  Future<void> pick() async{final v=await showDatePicker(context:context,initialDate:date,
    firstDate:widget.trip.startDate.subtract(const Duration(days:365)),
    lastDate:widget.trip.endDate.add(const Duration(days:365)));
    if(!mounted||v==null)return;setState(()=>date=v);}
  void submit(){if(!(keyForm.currentState?.validate()??false))return;keyForm.currentState!.save();Object result;
    if(widget.kind=='plan'){final old=widget.item as ItineraryItem?;
      result=old==null?ItineraryItem(id:DateTime.now().microsecondsSinceEpoch.toString(),tripId:widget.trip.id,
        title:title,location:location,notes:notes,dateTime:date,isCompleted:false):
        old.copyWith(title:title,location:location,notes:notes,dateTime:date);}
    else if(widget.kind=='expense'){final old=widget.item as Expense?;
      result=old==null?Expense(id:DateTime.now().microsecondsSinceEpoch.toString(),tripId:widget.trip.id,
        title:title,notes:notes,amount:amount,category:expenseCategory,date:date):
        old.copyWith(title:title,notes:notes,amount:amount,category:expenseCategory,date:date);}
    else{final old=widget.item as PackingItem?;
      result=old==null?PackingItem(id:DateTime.now().microsecondsSinceEpoch.toString(),tripId:widget.trip.id,
        name:title,category:packingCategory,quantity:quantity,isPacked:false):
        old.copyWith(name:title,category:packingCategory,quantity:quantity);}
    Navigator.pop(context,result);}
  @override Widget build(BuildContext context)=>SafeArea(child:Padding(
    padding:EdgeInsets.fromLTRB(20,8,20,MediaQuery.viewInsetsOf(context).bottom+20),
    child:Form(key:keyForm,child:ListView(shrinkWrap:true,children:[
      Text(widget.item==null?'Add ${widget.kind}':'Edit ${widget.kind}',style:Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height:16),
      TextFormField(initialValue:title,decoration:deco(widget.kind=='packing'?'Item name':'Title'),
        validator:(v)=>v==null||v.trim().isEmpty?'Required':null,onSaved:(v)=>title=v!.trim()),
      const SizedBox(height:12),
      if(widget.kind=='plan')...[TextFormField(initialValue:location,decoration:deco('Location'),onSaved:(v)=>location=v?.trim()??'')],
      if(widget.kind=='expense')...[
        TextFormField(initialValue:amount==0?'':amount.toString(),keyboardType:const TextInputType.numberWithOptions(decimal:true),
          decoration:deco('Amount (${widget.trip.currency})'),
          validator:(v)=>(double.tryParse(v?.trim()??'')??0)<=0?'Enter a valid amount':null,
          onSaved:(v)=>amount=double.parse(v!.trim())),
        const SizedBox(height:12),
        DropdownButtonFormField<ExpenseCategory>(initialValue:expenseCategory,decoration:deco('Category'),
          items:ExpenseCategory.values.map((e)=>DropdownMenuItem(value:e,child:Text(e.name))).toList(),
          onChanged:(v)=>setState(()=>expenseCategory=v??expenseCategory))],
      if(widget.kind=='packing')...[
        DropdownButtonFormField<PackingCategory>(initialValue:packingCategory,decoration:deco('Category'),
          items:PackingCategory.values.map((e)=>DropdownMenuItem(value:e,child:Text(e.name))).toList(),
          onChanged:(v)=>setState(()=>packingCategory=v??packingCategory)),
        Text('Quantity: $quantity'),Slider(value:quantity.toDouble(),min:1,max:20,divisions:19,onChanged:(v)=>setState(()=>quantity=v.round()))],
      if(widget.kind!='packing')...[
        ListTile(title:const Text('Date'),subtitle:Text(_date(date)),onTap:pick),
        TextFormField(initialValue:notes,minLines:3,maxLines:5,decoration:deco('Notes'),onSaved:(v)=>notes=v?.trim()??'')],
      const SizedBox(height:16),FilledButton(onPressed:submit,child:const Text('Save'))
    ]))));
  InputDecoration deco(String label)=>InputDecoration(labelText:label,border:const OutlineInputBorder());
}
