import 'package:flutter/material.dart';

Future<bool> confirmPermanentDelete(BuildContext context,{required String title,required String message}) async {
  return await showDialog<bool>(
    context:context,
    builder:(dialogContext)=>AlertDialog(
      title:Text(title),
      content:Text(message),
      actions:[
        TextButton(onPressed:()=>Navigator.pop(dialogContext,false),child:const Text('Abbrechen')),
        FilledButton(onPressed:()=>Navigator.pop(dialogContext,true),child:const Text('Endgültig löschen')),
      ],
    ),
  )??false;
}
