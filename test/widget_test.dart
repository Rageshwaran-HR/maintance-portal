import 'package:flutter_test/flutter_test.dart';

import 'package:maintenance_portal/main.dart';

void main() {
  testWidgets('shows login page by default', (WidgetTester tester) async {
    await tester.pumpWidget(const MaintenancePortalApp());

    expect(find.text('Maintenance Portal'), findsOneWidget);
    expect(find.text('Employee Sign In'), findsOneWidget);
  });
}