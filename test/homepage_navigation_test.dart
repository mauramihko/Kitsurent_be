import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umkm_fe/cartpage.dart';
import 'package:umkm_fe/catalogpage.dart';
import 'package:umkm_fe/homepage.dart';
import 'package:umkm_fe/riwayatpage.dart';
import 'package:umkm_fe/services/auth_service.dart';

void main() {
  setUp(() {
    CartManager.cartItems.value = [];
    OrderHistoryManager.orders.value = [];
    AuthService.logout();
  });

  testWidgets('catalog bottom-nav item opens the catalog page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    await tester.tap(find.byIcon(Icons.grid_view_rounded));
    await tester.pumpAndSettle();

    expect(find.text('KitsuRent Closet'), findsOneWidget);
  });

  testWidgets('profile bottom-nav item opens the profile page', (
    WidgetTester tester,
  ) async {
    AuthService.currentUser.value = const AuthUser(
      name: 'Maura Amelia',
      email: 'maura@example.com',
    );
    OrderHistoryManager.addOrder(
      customerName: 'Maura Amelia',
      address: 'Bandung',
      orderedAt: DateTime.now(),
      rentalStartAt: DateUtils.dateOnly(
        DateTime.now().add(const Duration(days: 1)),
      ),
      returnDueAt: DateUtils.dateOnly(
        DateTime.now().add(const Duration(days: 2)),
      ),
      items: [
        {
          'name': 'Cosplay Nezuko',
          'category': 'Anime',
          'image': '',
          'price': 350000,
          'qty': 1,
        },
      ],
    );
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Maura Amelia'), findsOneWidget);
    expect(find.text('maura@example.com'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
  });

  testWidgets('profile can log out to the login page', (
    WidgetTester tester,
  ) async {
    AuthService.currentUser.value = const AuthUser(
      name: 'Maura Amelia',
      email: 'maura@example.com',
    );
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log Out'));
    await tester.tap(find.text('Log Out').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log Out').last);
    await tester.pumpAndSettle();

    expect(AuthService.currentUser.value, isNull);
    expect(find.text('Sign In'), findsWidgets);
  });

  testWidgets('home adds a costume using the cart item format', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();

    final item = CartManager.cartItems.value.single as Map<String, dynamic>;
    expect(item['name'], 'Cosplay Nezuko');
    expect(item['qty'], 1);
    expect(CartManager.totalPrice, 350000);
  });

  testWidgets('catalog adds a costume using the cart item format', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogPage()));
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();

    final item = CartManager.cartItems.value.single as Map<String, dynamic>;
    expect(item['name'], 'Cosplay Nezuko');
    expect(item['qty'], 1);
    expect(CartManager.totalPrice, 350000);
  });
}
