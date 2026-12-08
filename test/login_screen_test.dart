import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_reader/features/auth/data/auth_repository.dart';
import 'package:news_reader/features/auth/presentation/auth_view_model.dart';
import 'package:news_reader/features/auth/presentation/login_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('shows validation errors for empty fields', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthViewModel(AuthRepository(prefs)),
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });
}
