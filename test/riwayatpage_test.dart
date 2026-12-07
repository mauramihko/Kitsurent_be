import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:umkm_fe/riwayatpage.dart';

void main() {
  setUp(() {
    OrderHistoryManager.orders.value = [];
  });

  test('order status moves through packing, shipping, and return', () {
    final orderedAt = DateTime(2026, 12, 1, 10);
    final order = RentalOrder(
      id: 'order-1',
      customerName: 'Maura Amelia',
      address: 'Bandung',
      orderedAt: orderedAt,
      rentalStartAt: DateTime(2026, 12, 2),
      returnDueAt: DateTime(2026, 12, 4),
      items: [
        {
          'name': 'Cosplay Nezuko',
          'category': 'Anime',
          'image': '',
          'price': 100000,
          'qty': 2,
        },
      ],
    );

    expect(order.statusAt(orderedAt), RentalOrderStatus.packaged);
    expect(
      order.statusAt(orderedAt.add(const Duration(days: 1))),
      RentalOrderStatus.shipping,
    );
    expect(
      order.statusAt(orderedAt.add(const Duration(days: 2))),
      RentalOrderStatus.shipping,
    );
    expect(
      order.statusAt(orderedAt.add(const Duration(days: 3))),
      RentalOrderStatus.returnDue,
    );
    expect(order.rentalDays, 2);
  });

  testWidgets('history shows order date and lets the user delete an order', (
    tester,
  ) async {
    OrderHistoryManager.addOrder(
      customerName: 'Maura Amelia',
      address: 'Bandung',
      orderedAt: DateTime(2026, 12, 6, 9, 15),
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

    await tester.pumpWidget(const MaterialApp(home: RiwayatPage()));

    expect(find.text('Tanggal pemesanan: 06/12/2026 09:15'), findsOneWidget);
    expect(find.text('Tanggal rental: 07/12/2026'), findsOneWidget);
    expect(find.text('Tanggal pengembalian: 08/12/2026'), findsOneWidget);
    expect(find.text('Dikemas'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus pesanan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus').last);
    await tester.pumpAndSettle();

    expect(find.text('Belum ada riwayat pesanan'), findsOneWidget);
  });
}
