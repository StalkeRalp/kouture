// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kouture/main.dart';
import 'package:kouture/services/auth_service.dart';
import 'package:kouture/services/product_service.dart';
import 'package:kouture/services/appointment_service.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthService()..initialize(),
          ),
          ChangeNotifierProvider(
            create: (_) => ProductService(),
          ),
          ChangeNotifierProvider(
            create: (_) => AppointmentService(),
          ),
        ],
        child: const KoutureApp(),
      ),
    );

    // Wait for initialization
    await tester.pumpAndSettle();

    // Verify that the app loads (should show login screen if not authenticated)
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
