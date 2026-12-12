import 'package:material_ui/material_ui.dart';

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

Future<bool> confirmDiscardChanges(BuildContext context) async {
  return await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Änderungen verwerfen?'),
      content: const Text('Du hast Änderungen vorgenommen, die noch nicht gespeichert wurden. Möchtest du sie wirklich verwerfen?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Weiter bearbeiten')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Verwerfen')),
      ],
    ),
  ) ?? false;
}

class UnsavedChangesGuard extends StatefulWidget {
  final bool hasUnsavedChanges;
  final Widget child;
  const UnsavedChangesGuard({super.key, required this.hasUnsavedChanges, required this.child});
  @override State<UnsavedChangesGuard> createState() => _UnsavedChangesGuardState();
}

class _UnsavedChangesGuardState extends State<UnsavedChangesGuard> {
  bool _allowPop = false;
  @override
  void didUpdateWidget(covariant UnsavedChangesGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasUnsavedChanges != oldWidget.hasUnsavedChanges) _allowPop = !widget.hasUnsavedChanges;
  }
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !widget.hasUnsavedChanges || _allowPop,
    onPopInvokedWithResult: (didPop, result) async {
      if (didPop || !widget.hasUnsavedChanges || _allowPop) return;
      final discard = await confirmDiscardChanges(context);
      if (!discard || !mounted) return;
      setState(() => _allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
    },
    child: widget.child,
  );
}
