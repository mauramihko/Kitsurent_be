import 'package:flutter/material.dart';

import 'riwayatpage.dart';
import 'services/auth_service.dart';

class CartManager {
  static final ValueNotifier<List> cartItems = ValueNotifier<List>([]);

  static void addItem({
    required String name,
    required String category,
    required String image,
    required int price,
  }) {
    final items = List<Map<String, dynamic>>.from(cartItems.value);
    final existingIndex = items.indexWhere(
      (item) => item['name'] == name && item['category'] == category,
    );

    if (existingIndex == -1) {
      items.add({
        'name': name,
        'category': category,
        'image': image,
        'price': price,
        'qty': 1,
      });
    } else {
      final item = items[existingIndex];
      items[existingIndex] = {...item, 'qty': (item['qty'] as int) + 1};
    }

    cartItems.value = items;
  }

  static int get totalPrice => cartItems.value.fold<int>(
    0,
    (total, item) =>
        total + ((item['price'] as num) * (item['qty'] as num)).toInt(),
  );

  static void updateQty(int index, int change) {
    final items = List<Map<String, dynamic>>.from(cartItems.value);
    final item = items[index];
    final updatedQty = (item['qty'] as int) + change;

    if (updatedQty <= 0) {
      items.removeAt(index);
    } else {
      items[index] = {...item, 'qty': updatedQty};
    }

    cartItems.value = items;
  }
}

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Color primaryOrange = const Color(0xFFE85D04);
  final Color darkAccent = const Color(0xFF2B1912);
  final Color bgCream = const Color(0xFFFFFAF7);

  // Fungsi helper untuk format angka ke Rupiah
  String _formatRupiah(int number) {
    String str = number.toString();
    String result = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      result = str[i] + result;
      count++;
      if (count == 3 && i != 0) {
        result = '.$result';
        count = 0;
      }
    }
    return 'Rp $result';
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  // Fungsi untuk menampilkan Pop-Up Form Checkout
  void _showCheckoutDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final user = AuthService.currentUser.value;
    final profileDetails = AuthService.profileDetails.value;
    nameController.text = user?.name ?? '';
    addressController.text = profileDetails.address;

    final rentalDays = CartManager.cartItems.value.fold<int>(1, (days, item) {
      final itemDays = (item['qty'] as num).toInt();
      return itemDays > days ? itemDays : days;
    });
    var selectedRentalDate = DateUtils.dateOnly(
      DateTime.now().add(const Duration(days: 1)),
    );
    var selectedReturnDate = selectedRentalDate.add(Duration(days: rentalDays));

    // Pilihan metode pembayaran: 'digital' atau 'cod'
    String selectedPaymentMethod = 'digital';
    var useSavedWallet = profileDetails.hasWallet;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            final selectedRentalDays = selectedReturnDate
                .difference(selectedRentalDate)
                .inDays;
            final selectedRentalTotal = CartManager.cartItems.value.fold<int>(
              0,
              (total, item) =>
                  total + ((item['price'] as num) * selectedRentalDays).toInt(),
            );

            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Tutup checkout',
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close, color: darkAccent),
                        ),
                        Expanded(
                          child: Text(
                            'Konfirmasi Sewa Kostum',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: darkAccent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Nama Lengkap',
                        labelStyle: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                        prefixIcon: Icon(
                          Icons.person_outline,
                          color: primaryOrange,
                        ),
                        filled: true,
                        fillColor: bgCream,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Input Alamat
                    TextField(
                      controller: addressController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Alamat Rumah / Pengiriman',
                        helperText: profileDetails.address.isNotEmpty
                            ? 'Diisi dari profil'
                            : null,
                        labelStyle: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                        prefixIcon: Icon(
                          Icons.location_on_outlined,
                          color: primaryOrange,
                        ),
                        filled: true,
                        fillColor: bgCream,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      'Tanggal Sewa',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: darkAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final firstRentalDate = DateUtils.dateOnly(
                            DateTime.now().add(const Duration(days: 1)),
                          );
                          final currentRentalDays = selectedReturnDate
                              .difference(selectedRentalDate)
                              .inDays;
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: selectedRentalDate,
                            firstDate: firstRentalDate,
                            lastDate: firstRentalDate.add(
                              const Duration(days: 364),
                            ),
                          );
                          if (pickedDate != null) {
                            setStateModal(() {
                              selectedRentalDate = DateUtils.dateOnly(
                                pickedDate,
                              );
                              selectedReturnDate = selectedRentalDate.add(
                                Duration(days: currentRentalDays),
                              );
                            });
                          }
                        },
                        icon: Icon(
                          Icons.calendar_month_outlined,
                          color: primaryOrange,
                        ),
                        label: Text(
                          _formatDate(selectedRentalDate),
                          style: TextStyle(color: darkAccent),
                        ),
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tanggal Pengembalian',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: darkAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: selectedReturnDate,
                            firstDate: selectedRentalDate.add(
                              const Duration(days: 1),
                            ),
                            lastDate: selectedRentalDate.add(
                              const Duration(days: 3650),
                            ),
                          );
                          if (pickedDate != null) {
                            setStateModal(() {
                              selectedReturnDate = DateUtils.dateOnly(
                                pickedDate,
                              );
                            });
                          }
                        },
                        icon: Icon(
                          Icons.assignment_return_outlined,
                          color: primaryOrange,
                        ),
                        label: Text(
                          _formatDate(selectedReturnDate),
                          style: TextStyle(color: darkAccent),
                        ),
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: bgCream,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Durasi sewa: $selectedRentalDays hari',
                            style: TextStyle(
                              color: darkAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _formatRupiah(selectedRentalTotal),
                            style: TextStyle(
                              color: primaryOrange,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Pilihan Metode Pembayaran
                    Text(
                      'Metode Pembayaran',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: darkAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text(
                              'Digital (E-Wallet)',
                              style: TextStyle(fontSize: 12),
                            ),
                            value: 'digital',
                            groupValue: selectedPaymentMethod,
                            activeColor: primaryOrange,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (value) {
                              setStateModal(() {
                                selectedPaymentMethod = value!;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile<String>(
                            title: const Text(
                              'Bayar di Tempat',
                              style: TextStyle(fontSize: 12),
                            ),
                            value: 'cod',
                            groupValue: selectedPaymentMethod,
                            activeColor: primaryOrange,
                            contentPadding: EdgeInsets.zero,
                            onChanged: (value) {
                              setStateModal(() {
                                selectedPaymentMethod = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    // Kotak Nomor HP / Rekening jika pilih Digital
                    if (selectedPaymentMethod == 'digital') ...[
                      const SizedBox(height: 8),
                      if (profileDetails.hasWallet) ...[
                        RadioListTile<bool>(
                          value: true,
                          groupValue: useSavedWallet,
                          activeColor: primaryOrange,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${profileDetails.walletProvider} tersimpan',
                            style: const TextStyle(fontSize: 13),
                          ),
                          subtitle: Text(
                            profileDetails.walletAccount,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          onChanged: (value) {
                            setStateModal(() => useSavedWallet = value!);
                          },
                        ),
                        RadioListTile<bool>(
                          value: false,
                          groupValue: useSavedWallet,
                          activeColor: primaryOrange,
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Gunakan e-wallet lain',
                            style: TextStyle(fontSize: 13),
                          ),
                          onChanged: (value) {
                            setStateModal(() => useSavedWallet = value!);
                          },
                        ),
                      ],
                      if (!useSavedWallet)
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Nomor HP / Akun E-Wallet',
                            labelStyle: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                            prefixIcon: Icon(
                              Icons.phone_android,
                              color: primaryOrange,
                            ),
                            filled: true,
                            fillColor: bgCream,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                    ],

                    const SizedBox(height: 24),

                    // Tombol Selesaikan Pesanan
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (nameController.text.isEmpty ||
                              addressController.text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Nama dan alamat wajib diisi ya!',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          if (selectedPaymentMethod == 'digital' &&
                              !useSavedWallet &&
                              phoneController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Nomor e-wallet wajib diisi ya!'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          OrderHistoryManager.addOrder(
                            customerName: nameController.text.trim(),
                            address: addressController.text.trim(),
                            rentalStartAt: selectedRentalDate,
                            returnDueAt: selectedReturnDate,
                            items: CartManager.cartItems.value
                                .map<Map<String, dynamic>>(
                                  (item) => {
                                    ...Map<String, dynamic>.from(item),
                                    'qty': selectedRentalDays,
                                  },
                                )
                                .toList(),
                          );
                          CartManager.cartItems.value = [];
                          Navigator.pop(context);
                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Pesanan berhasil dibuat atas nama ${nameController.text}!',
                              ),
                              backgroundColor: Colors.green.shade600,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'SELESAIKAN PESANAN',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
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
          'Tas Sewa KitsuRent',
          style: TextStyle(
            color: darkAccent,
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<List>(
        valueListenable: CartManager.cartItems,
        builder: (context, items, _) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 80,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tas sewamu masih kosong nih!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: darkAccent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Yuk pilih kostum favoritmu di Katalog',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              item['image'],
                              width: 70,
                              height: 80,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 70,
                                height: 80,
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.image_not_supported),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['category'],
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: primaryOrange,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item['name'],
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: darkAccent,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${_formatRupiah(item['price'])} / hari',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: darkAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              _qtyButton(
                                icon: Icons.remove,
                                onTap: () => CartManager.updateQty(index, -1),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  '${item['qty']} hr',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: darkAccent,
                                  ),
                                ),
                              ),
                              _qtyButton(
                                icon: Icons.add,
                                onTap: () => CartManager.updateQty(index, 1),
                                isAdd: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 15,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Biaya Sewa',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _formatRupiah(CartManager.totalPrice),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: primaryOrange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _showCheckoutDialog(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryOrange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            'CHECKOUT SEKARANG',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _qtyButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isAdd = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isAdd ? primaryOrange : const Color(0xFFFFEDE0),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 14,
          color: isAdd ? Colors.white : primaryOrange,
        ),
      ),
    );
  }
}
