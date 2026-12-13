import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showPreviewBadge(WidgetTester tester, Widget badge) async {
  await tester.pumpWidget(MaterialApp(home: Center(child: badge)));
  await tester.pump();
}
