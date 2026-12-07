import 'dart:async';

import 'package:flutter/material.dart';

enum RentalOrderStatus { packaged, shipping, returnDue }

class RentalOrder {
  RentalOrder({
    required this.id,
    required this.customerName,
    required this.address,
    required this.orderedAt,
    DateTime? rentalStartAt,
    DateTime? returnDueAt,
    required List<Map<String, dynamic>> items,
  }) : rentalStartAt = DateUtils.dateOnly(
          rentalStartAt ?? orderedAt.add(const Duration(days: 1)),
        ),
        returnDueAt = DateUtils.dateOnly(
          returnDueAt ??
              (rentalStartAt ?? orderedAt.add(const Duration(days: 1)))
                  .add(const Duration(days: 1)),
        ),
        items = List.unmodifiable(
          items.map((item) => Map<String, dynamic>.unmodifiable(item)),
        ) {
    if (!this.returnDueAt.isAfter(this.rentalStartAt)) {
      throw ArgumentError.value(
        returnDueAt,
        'returnDueAt',
        'Return date must be after the rental start date.',
      );
    }
  }

  final String id;
  final String customerName;
  final String address;
  final DateTime orderedAt;
  final DateTime rentalStartAt;
  final DateTime returnDueAt;
  final List<Map<String, dynamic>> items;

  int get rentalDays => returnDueAt.difference(rentalStartAt).inDays;

  int get totalPrice => items.fold<int>(
        0,
        (total, item) =>
            total +
            ((item['price'] as num) * (item['qty'] as num)).toInt(),
      );

  RentalOrderStatus statusAt(DateTime now) {
    if (now.isBefore(rentalStartAt)) {
      return RentalOrderStatus.packaged;
    }

    if (now.isBefore(returnDueAt)) {
      return RentalOrderStatus.shipping;
    }

    return RentalOrderStatus.returnDue;
  }
}

class OrderHistoryManager {
  static final ValueNotifier<List<RentalOrder>> orders =
      ValueNotifier<List<RentalOrder>>([]);

  static void addOrder({
    required String customerName,
    required String address,
    required List<Map<String, dynamic>> items,
    DateTime? orderedAt,
    DateTime? rentalStartAt,
    DateTime? returnDueAt,
  }) {
    final now = orderedAt ?? DateTime.now();
    final order = RentalOrder(
      id: now.microsecondsSinceEpoch.toString(),
      customerName: customerName,
      address: address,
      orderedAt: now,
      rentalStartAt: rentalStartAt,
      returnDueAt: returnDueAt,
      items: items,
    );
    orders.value = [order, ...orders.value];
  }

  static void deleteOrder(String id) {
    orders.value = orders.value.where((order) => order.id != id).toList();
  }
}

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final Color primaryOrange = const Color(0xFFE85D04);
  final Color darkAccent = const Color(0xFF2B1912);
  final Color bgCream = const Color(0xFFFFFAF7);
  Timer? _statusRefreshTimer;

  @override
  void initState() {
    super.initState();
    _statusRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _statusRefreshTimer?.cancel();
    super.dispose();
  }

  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final formatted = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        formatted.write('.');
      }
      formatted.write(digits[index]);
    }
    return 'Rp $formatted';
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    final hour = localDate.hour.toString().padLeft(2, '0');
    final minute = localDate.minute.toString().padLeft(2, '0');
    return '$day/$month/${localDate.year} $hour:$minute';
  }

  String _formatCalendarDate(DateTime date) {
    final localDate = date.toLocal();
    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    return '$day/$month/${localDate.year}';
  }

  Future<void> _confirmDelete(RentalOrder order) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus riwayat pesanan?'),
        content: const Text('Pesanan ini akan dihapus dari daftar riwayat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      OrderHistoryManager.deleteOrder(order.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgCream,
      appBar: AppBar(
        backgroundColor: bgCream,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: darkAccent),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Riwayat Pesanan',
          style: TextStyle(
            color: darkAccent,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<List<RentalOrder>>(
        valueListenable: OrderHistoryManager.orders,
        builder: (context, orders, _) {
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 76,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada riwayat pesanan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkAccent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pesanan yang berhasil checkout akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) => _buildOrderCard(orders[index]),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(RentalOrder order) {
    final status = order.statusAt(DateTime.now());
    final statusLabel = switch (status) {
      RentalOrderStatus.packaged => 'Dikemas',
      RentalOrderStatus.shipping => 'Dalam Pengiriman',
      RentalOrderStatus.returnDue => 'Pengembalian',
    };
    final statusIcon = switch (status) {
      RentalOrderStatus.packaged => Icons.inventory_2_outlined,
      RentalOrderStatus.shipping => Icons.local_shipping_outlined,
      RentalOrderStatus.returnDue => Icons.assignment_return_outlined,
    };
    final statusColor = switch (status) {
      RentalOrderStatus.packaged => Colors.orange.shade800,
      RentalOrderStatus.shipping => Colors.blue.shade700,
      RentalOrderStatus.returnDue => primaryOrange,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pesanan #${order.id.substring(order.id.length - 6)}',
                  style: TextStyle(
                    color: darkAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Hapus pesanan',
                visualDensity: VisualDensity.compact,
                onPressed: () => _confirmDelete(order),
                icon: Icon(Icons.delete_outline, color: Colors.red.shade600),
              ),
            ],
          ),
          Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 16,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                'Tanggal pemesanan: ${_formatDate(order.orderedAt)}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.event_available_outlined,
                size: 16,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                'Tanggal rental: ${_formatCalendarDate(order.rentalStartAt)}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.assignment_return_outlined,
                size: 16,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Text(
                'Tanggal pengembalian: ${_formatCalendarDate(order.returnDueAt)}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, color: statusColor, size: 16),
                const SizedBox(width: 6),
                Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 8),
          ...order.items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['name'] as String,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: darkAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item['qty']} hari sewa',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatRupiah(
                      ((item['price'] as num) * (item['qty'] as num)).toInt(),
                    ),
                    style: TextStyle(
                      color: darkAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Divider(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total sewa',
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _formatRupiah(order.totalPrice),
                style: TextStyle(
                  color: primaryOrange,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
