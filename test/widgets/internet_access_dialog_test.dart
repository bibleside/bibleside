import 'package:bible_side/ui/dialogs/internet_access/internet_access_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stacked_services/stacked_services.dart';

void main() {
  Future<DialogResponse?> tapButton(WidgetTester tester, String label) async {
    DialogResponse? response;
    await tester.pumpWidget(MaterialApp(
      home: InternetAccessDialog(
        request: DialogRequest(
          title: 'Allow internet access?',
          description: 'Bibleside works fully offline.',
          mainButtonTitle: 'Allow',
          secondaryButtonTitle: "Don't allow",
        ),
        completer: (r) => response = r,
      ),
    ));
    expect(find.text('Allow internet access?'), findsOneWidget);
    await tester.tap(find.text(label));
    return response;
  }

  testWidgets('"Allow" confirms', (tester) async {
    expect((await tapButton(tester, 'Allow'))?.confirmed, isTrue);
  });

  testWidgets('"Don\'t allow" declines', (tester) async {
    expect((await tapButton(tester, "Don't allow"))?.confirmed, isFalse);
  });
}
