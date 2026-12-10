import 'package:material_ui/material_ui.dart';
import 'package:stacked_services/stacked_services.dart';

class InternetAccessDialog extends StatelessWidget {
  final DialogRequest request;
  final Function(DialogResponse) completer;

  const InternetAccessDialog({
    super.key,
    required this.request,
    required this.completer,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(request.title ?? ''),
      content: Text(request.description ?? ''),
      actions: [
        TextButton(
          onPressed: () => completer(DialogResponse(confirmed: false)),
          child: Text(request.secondaryButtonTitle ?? ''),
        ),
        TextButton(
          onPressed: () => completer(DialogResponse(confirmed: true)),
          child: Text(request.mainButtonTitle ?? ''),
        ),
      ],
    );
  }
}
