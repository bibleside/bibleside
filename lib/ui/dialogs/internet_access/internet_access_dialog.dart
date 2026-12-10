import 'package:material_ui/material_ui.dart';
import 'package:stacked_services/stacked_services.dart';

class InternetAccessDialog extends StatelessWidget {
  final DialogRequest request;
  final Function(DialogResponse) completer;

  static const biblesideBlue = const Color(0xFF1F3D57);

  const InternetAccessDialog({
    super.key,
    required this.request,
    required this.completer,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(request.title ?? '', style: TextStyle(color: biblesideBlue)),
      content: Text(request.description ?? '', style: TextStyle(color: biblesideBlue.withAlpha(190))),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: biblesideBlue,
          ),
          onPressed: () => completer(DialogResponse(confirmed: false)),
          child: Text(request.secondaryButtonTitle ?? ''),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: biblesideBlue,
          ),
          onPressed: () => completer(DialogResponse(confirmed: true)),
          child: Text(request.mainButtonTitle ?? ''),
        ),
      ],
    );
  }
}
