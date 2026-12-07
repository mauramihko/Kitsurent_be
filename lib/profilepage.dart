import 'dart:async';

import 'package:flutter/material.dart';

import 'loginpage.dart';
import 'riwayatpage.dart';
import 'services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color primaryOrange = Color(0xFFE85D04);
  static const Color darkAccent = Color(0xFF2B1912);
  static const Color bgCream = Color(0xFFFFFAF7);
  static const List<String> _walletProviders = [
    'GoPay',
    'OVO',
    'DANA',
    'LinkAja',
    'ShopeePay',
  ];
  Timer? _statusRefreshTimer;

  @override
  void initState() {
    super.initState();
    _statusRefreshTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _statusRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Kamu perlu login kembali untuk masuk ke akun ini.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    AuthService.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _editAddress(UserProfileDetails details) async {
    final controller = TextEditingController(text: details.address);
    final address = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Alamat Rumah'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Alamat lengkap',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (address != null) {
      AuthService.updateProfileDetails(
        UserProfileDetails(
          address: address,
          walletProvider: details.walletProvider,
          walletAccount: details.walletAccount,
        ),
      );
    }
  }

  Future<void> _editProfile(AuthUser? user) async {
    if (user == null) return;

    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: user.name);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: user.email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, nameController.text.trim());
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    nameController.dispose();

    if (name != null) AuthService.updateUserName(name);
  }

  Future<void> _editWallet(UserProfileDetails details) async {
    final controller = TextEditingController(text: details.walletAccount);
    var selectedProvider = details.walletProvider.isNotEmpty
        ? details.walletProvider
        : _walletProviders.first;
    final updatedDetails = await showDialog<UserProfileDetails>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('E-Wallet'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedProvider,
                decoration: const InputDecoration(
                  labelText: 'Penyedia e-wallet',
                  border: OutlineInputBorder(),
                ),
                items: _walletProviders
                    .map(
                      (provider) => DropdownMenuItem(
                        value: provider,
                        child: Text(provider),
                      ),
                    )
                    .toList(),
                onChanged: (provider) {
                  if (provider != null) {
                    setStateDialog(() => selectedProvider = provider);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor akun / nomor HP',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  UserProfileDetails(
                    address: details.address,
                    walletProvider: selectedProvider,
                    walletAccount: controller.text.trim(),
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();

    if (updatedDetails != null) {
      AuthService.updateProfileDetails(updatedDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AuthUser?>(
      valueListenable: AuthService.currentUser,
      builder: (context, user, _) {
        return Scaffold(
          backgroundColor: bgCream,
          appBar: AppBar(
            backgroundColor: bgCream,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              color: darkAccent,
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Profil',
              style: TextStyle(
                color: darkAccent,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 30),
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  _buildAvatar(),
                  const SizedBox(height: 14),
                  Text(
                    user?.name ?? 'Pengguna',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: darkAccent,
                    ),
                  ),
                  if (user != null && user.email.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  ValueListenableBuilder<List<RentalOrder>>(
                    valueListenable: OrderHistoryManager.orders,
                    builder: (context, orders, _) => _buildOrderStats(orders),
                  ),
                  const SizedBox(height: 24),
                  ValueListenableBuilder<UserProfileDetails>(
                    valueListenable: AuthService.profileDetails,
                    builder: (context, details, _) => _buildMenu(details, user),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: 112,
      height: 112,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: primaryOrange, width: 4),
        color: Colors.white,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/image1.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFFFFEDE0),
            alignment: Alignment.center,
            child: Icon(
              Icons.person_outline_rounded,
              size: 52,
              color: primaryOrange.withOpacity(0.75),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderStats(List<RentalOrder> orders) {
    final now = DateTime.now();
    int countFor(RentalOrderStatus status) =>
        orders.where((order) => order.statusAt(now) == status).length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildOrderStatusItem(
            countFor(RentalOrderStatus.packaged),
            'Dikemas',
            Icons.shopping_bag_outlined,
            primaryOrange,
          ),
          _buildDivider(),
          _buildOrderStatusItem(
            countFor(RentalOrderStatus.shipping),
            'Dikirim',
            Icons.local_shipping_outlined,
            Colors.blue,
          ),
          _buildDivider(),
          _buildOrderStatusItem(
            countFor(RentalOrderStatus.returnDue),
            'Pengembalian',
            Icons.assignment_returned_outlined,
            Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderStatusItem(
    int count,
    String label,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 6),
        Text(
          '$count',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(height: 35, width: 1, color: Colors.grey.shade200);
  }

  Widget _buildMenu(UserProfileDetails details, AuthUser? user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            _buildMenuItem(
              Icons.person_outline,
              'Edit Profil',
              () => _editProfile(user),
            ),
            _buildMenuItem(
              Icons.account_balance_wallet_outlined,
              'My Wallet',
              () => _editWallet(details),
              subtitle: details.hasWallet
                  ? '${details.walletProvider} • ${details.walletAccount}'
                  : 'Belum diatur',
            ),
            _buildMenuItem(
              Icons.location_on_outlined,
              'Alamat Rumah',
              () => _editAddress(details),
              subtitle: details.address.isEmpty
                  ? 'Belum diatur'
                  : details.address,
            ),
            _buildMenuItem(
              Icons.receipt_long_outlined,
              'History Pembelian',
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RiwayatPage()),
                );
              },
            ),
            _buildMenuItem(
              Icons.logout,
              'Log Out',
              _confirmLogout,
              isLogout: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    String? subtitle,
    bool isLogout = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isLogout ? Colors.red.shade50 : const Color(0xFFFFEDE0),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: isLogout ? Colors.red : primaryOrange,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: isLogout ? Colors.red : darkAccent,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: Colors.grey.shade400,
      ),
    );
  }
}
