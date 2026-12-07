import 'dart:core';
import 'package:flutter/material.dart';

import 'cartpage.dart';
import 'catalogpage.dart';
import 'loginpage.dart';
import 'profilepage.dart';
import 'riwayatpage.dart';
import 'services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedCategoryIndex = 0;
  int _selectedNavIndex = 0;

  // Controller untuk Jumbotron Slider
  final PageController _jumbotronController = PageController();
  int _currentJumbotronIndex = 0;

  // Controller untuk Search Bar di Home
  final TextEditingController _searchController = TextEditingController();

  // Palet Warna Oranye Cakep & Estetik KitsuRent
  final Color primaryOrange = const Color(0xFFE85D04);
  final Color darkAccent = const Color(0xFF2B1912);
  final Color softPeach = const Color(0xFFFFEDE0);
  final Color bgCream = const Color(0xFFFFFAF7);

  // Pilihan Kategori Kostum
  final List<Map<String, dynamic>> categories = [
    {'label': 'Anime', 'icon': Icons.auto_awesome},
    {'label': 'Formal', 'icon': Icons.checkroom},
    {'label': 'Tradisional', 'icon': Icons.temple_buddhist},
  ];

  // Data Banner Jumbotron untuk Carousel Slider (Bisa digeser)
  final List<Map<String, dynamic>> jumbotronData = [
    {
      'tag': 'KOSTUM TERBAIK • GAYA MAKSIMAL',
      'title': 'Tampil Memukau,\nTanpa Ribet.',
      'desc':
          'Sewa kostum anime, formal, hingga pakaian adat berkualitas dalam satu aplikasi.',
      'image': 'assets/images/image4.png',
    },
    {
      'tag': 'PROMO WEEKEND • SPESIAL EVENT',
      'title': 'Diskon Spesial\nHingga 50%.',
      'desc':
          'Nikmati penawaran menarik khusus penyewaan kostum di akhir pekan ini.',
      'image': 'assets/images/image2.png',
    },
    {
      'tag': 'KOSTUM TERBARU • READY TO WEAR',
      'title': 'Koleksi Adat\nNusantara Lengkap.',
      'desc':
          'Temukan berbagai pakaian tradisional terbaik untuk berbagai acara spesialmu.',
      'image': 'assets/images/image3.png',
    },
  ];

  // Data Katalog Kostum Lengkap dengan Key 'image' untuk Asset Lokal
  final List<Map<String, dynamic>> popularCostumes = [
    {
      'name': 'Cosplay Nezuko',
      'category': 'Anime',
      'desc': 'Kimono pink lengkap dengan bambu & haori',
      'rating': '4.9 (1.2k+)',
      'price': 'Rp 350rb',
      'priceAmount': 350000,
      'tag': 'TERLARIS',
      'color': const Color(0xFFFFD6E0),
      'image': 'assets/images/custom1.png',
    },
    {
      'name': 'Classic Tuxedo',
      'category': 'Formal',
      'desc': 'Setelan jas hitam slim-fit & dasi kupu-kupu',
      'rating': '4.8 (850+)',
      'price': 'Rp 150rb',
      'priceAmount': 150000,
      'tag': 'POPULER',
      'color': const Color(0xFFE2E8F0),
      'image': 'assets/images/custom2.png',
    },
    {
      'name': 'Kebaya Jawa',
      'category': 'Tradisional',
      'desc': 'Kebaya beludru hitam dengan kain batik',
      'rating': '4.9 (640+)',
      'price': 'Rp 200rb',
      'priceAmount': 200000,
      'tag': 'PILIHAN',
      'color': const Color(0xFFFDE68A),
      'image': 'assets/images/custom3.png',
    },
  ];

  @override
  void dispose() {
    _jumbotronController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _addToCart(Map<String, dynamic> item) {
    CartManager.addItem(
      name: item['name'] as String,
      category: item['category'] as String,
      image: item['image'] as String,
      price: item['priceAmount'] as int,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item['name']} ditambahkan ke keranjang sewa!'),
        backgroundColor: primaryOrange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgCream,
      // SIDEBAR (DRAWER) SESUAI REQUEST
      drawer: Drawer(
        backgroundColor: bgCream,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: primaryOrange,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(Icons.pets, color: Colors.white, size: 36),
                  const SizedBox(height: 10),
                  const Text(
                    'KitsuRent',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Costume Rental House',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.home_rounded, color: primaryOrange),
              title: const Text('Home', style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.grid_view_rounded, color: primaryOrange),
              title: const Text('Katalog', style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CatalogPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.receipt_long_rounded, color: primaryOrange),
              title: const Text('Riwayat', style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RiwayatPage()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.person_outline_rounded, color: primaryOrange),
              title: const Text('Profil', style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                AuthService.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) => const LoginPage(),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP HEADER (Ikon Keranjang Dihapus, Ikon Menu Membuka Sidebar)
              Builder(
                builder: (context) => _buildHeader(context),
              ),
              const SizedBox(height: 16),

              // 2. SEARCH BAR DENGAN TOMBOL ENTER DI SEBELAHNYA
              _buildSearchBar(),
              const SizedBox(height: 20),

              // 3. JUMBOTRON BANNER SLIDER (Bisa Digeser & Full Background)
              _buildJumbotron(),
              const SizedBox(height: 24),

              // 4. KATEGORI (Anime, Formal, Tradisional)
              _buildCategorySection(),
              const SizedBox(height: 24),

              // 5. POPULAR PICKS (Katalog Kostum)
              _buildPopularPicks(),
              const SizedBox(height: 24),

              // 6. SPECIAL OFFER BANNER
              _buildSpecialOffer(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      // 7. BOTTOM NAVIGATION BAR
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryOrange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.pets, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KitsuRent',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: primaryOrange,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  'COSTUME RENTAL HOUSE',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: darkAccent.withOpacity(0.6),
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ],
        ),
        // Ikon keranjang dihapus, tersisa tombol menu garis tiga untuk membuka sidebar
        IconButton(
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
          icon: Icon(Icons.menu, color: darkAccent, size: 28),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                icon: Icon(Icons.location_on, color: primaryOrange, size: 20),
                hintText: 'Cari kostum favoritmu...',
                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Tombol Enter / Search di sebelah kanan search bar
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CatalogPage(
                  initialSearch: _searchController.text,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryOrange,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primaryOrange.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildJumbotron() {
    return Column(
      children: [
        Container(
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: primaryOrange.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: PageView.builder(
            controller: _jumbotronController,
            itemCount: jumbotronData.length,
            onPageChanged: (index) {
              setState(() {
                _currentJumbotronIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final banner = jumbotronData[index];
              return ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      banner['image']!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: darkAccent);
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            darkAccent.withOpacity(0.92),
                            darkAccent.withOpacity(0.4),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            banner['tag']!,
                            style: TextStyle(
                              color: softPeach.withOpacity(0.9),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            banner['title']!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            banner['desc']!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 10,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(jumbotronData.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentJumbotronIndex == index ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentJumbotronIndex == index
                    ? primaryOrange
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCategorySection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(categories.length, (index) {
        final isSelected = _selectedCategoryIndex == index;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedCategoryIndex = index;
            });
          },
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: isSelected ? primaryOrange : softPeach,
                  shape: BoxShape.circle,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: primaryOrange.withOpacity(0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Icon(
                  categories[index]['icon'] as IconData,
                  color: isSelected ? Colors.white : primaryOrange,
                  size: 30,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                categories[index]['label'] as String,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? primaryOrange : darkAccent,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildPopularPicks() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Popular Picks',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: darkAccent,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CatalogPage()),
                );
              },
              child: Text(
                'Lihat Semua →',
                style: TextStyle(
                  color: primaryOrange,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 270,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: popularCostumes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final item = popularCostumes[index];
              return Container(
                width: 165,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: item['color'] as Color,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                item['image'] as String,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Center(
                                    child: Icon(
                                      Icons.image_not_supported,
                                      color: darkAccent.withOpacity(0.5),
                                      size: 36,
                                    ),
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item['tag'] as String,
                                  style: TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.w900,
                                    color: primaryOrange,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      flex: 4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: darkAccent,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item['desc'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 12,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                item['rating'] as String,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item['price']}/hr',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                    color: darkAccent,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _addToCart(item),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: primaryOrange,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.add,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSpecialOffer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [softPeach, const Color(0xFFFFD8BE)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Promo Spesial Event',
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: primaryOrange,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'DISKON 20%',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: darkAccent,
                  ),
                ),
                Text(
                  'Untuk sewa kostum akhir pekan',
                  style: TextStyle(
                    fontSize: 11,
                    color: darkAccent.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: darkAccent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'KLAIM PROMO →',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.local_offer_rounded,
            size: 64,
            color: primaryOrange.withOpacity(0.85),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_rounded, 'Home', 0),
          _navItem(Icons.grid_view_rounded, 'Katalog', 1),
          GestureDetector(
            onTap: () {
              setState(() => _selectedNavIndex = 2);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartPage()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: darkAccent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primaryOrange.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.shopping_bag_rounded,
                color: primaryOrange,
                size: 26,
              ),
            ),
          ),
          _navItem(Icons.receipt_long_rounded, 'Riwayat', 3),
          _navItem(Icons.person_outline_rounded, 'Profil', 4),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final isSelected = _selectedNavIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CatalogPage()),
          );
        } else if (index == 4) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfilePage()),
          );
        } else if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RiwayatPage()),
          );
        } else {
          setState(() => _selectedNavIndex = index);
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? primaryOrange : Colors.grey.shade400,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? primaryOrange : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}