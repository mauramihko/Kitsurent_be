import 'package:flutter/material.dart';
import 'cartpage.dart';
import 'profilepage.dart';
import 'riwayatpage.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, this.initialSearch = ''});

  final String initialSearch;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  // Indikator kategori dan Bottom Nav
  int _selectedCategoryIndex = 0;
  int _selectedNavIndex = 1; // Default ke halaman Katalog (index 1)

  // Controller untuk Search Bar agar berfungsi
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Kategori disamakan dengan pilihan di Home.
  final List<String> categories = ['Semua', 'Anime', 'Formal', 'Tradisional'];

  // Palet Warna Estetik KitsuRent
  final Color primaryBrown = const Color(0xFF2B1912);
  final Color accentOrange = const Color(0xFFE85D04);
  final Color darkAccent = const Color(0xFF2B1912);
  final Color bgCream = const Color(0xFFFFFAF7);
  final Color cardBg = const Color(0xFFFFFFFF);

  // Data 8 Kotak Kostum
  final List<Map<String, String>> costumeList = [
    {
      'name': 'Cosplay Nezuko',
      'category': 'Anime',
      'desc': 'Kimono pink lengkap dengan bambu & haori',
      'price': 'Rp 350.000',
      'image': 'assets/images/custom1.png',
    },
    {
      'name': 'Classic Tuxedo',
      'category': 'Formal',
      'desc': 'Setelan jas hitam slim-fit & dasi kupu',
      'price': 'Rp 150.000',
      'image': 'assets/images/custom2.png',
    },
    {
      'name': 'Kebaya Jawa',
      'category': 'Tradisional',
      'desc': 'Kebaya beludru hitam dengan kain batik',
      'price': 'Rp 200.000',
      'image': 'assets/images/custom3.png',
    },
    {
      'name': 'Nefer',
      'category': 'Anime',
      'desc': 'Kostum character genshin',
      'price': 'Rp 280.000',
      'image': 'assets/images/custom4.png',
    },
    {
      'name': 'Modern Gown Party',
      'category': 'Formal',
      'desc': 'Gaun panjang elegan untuk pesta malam',
      'price': 'Rp 400.000',
      'image': 'assets/images/custom5.png',
    },
    {
      'name': 'Baju Burok Bali',
      'category': 'Tradisional',
      'desc': 'Pakaian adat Bali lengkap dengan mahkota',
      'price': 'Rp 320.000',
      'image': 'assets/images/custom6.png',
    },
    {
      'name': 'Lohen',
      'category': 'Anime',
      'desc': 'Ksatria dari Genshin impact',
      'price': 'Rp 250.000',
      'image': 'assets/images/custom7.png',
    },
    {
      'name': 'Jas Formal Blazer Wanita',
      'category': 'Formal',
      'desc': 'Blazer kasual modern untuk acara semi-formal',
      'price': 'Rp 180.000',
      'image': 'assets/images/custom8.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialSearch;
    _searchQuery = widget.initialSearch.trim().toLowerCase();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _addToCart(Map<String, String> item) {
    final price = int.parse(item['price']!.replaceAll(RegExp(r'[^0-9]'), ''));
    CartManager.addItem(
      name: item['name']!,
      category: item['category']!,
      image: item['image']!,
      price: price,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${item['name']} ditambahkan ke keranjang sewa!'),
        backgroundColor: accentOrange,
      ),
    );
  }

  // Fungsi untuk menampilkan Pop-Up Card Detail Produk saat diklik
  void _showProductDetail(BuildContext context, Map<String, String> item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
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
              const SizedBox(height: 20),
              // Gambar produk di pop-up
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  item['image']!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 220,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.image_not_supported, size: 50),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accentOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item['category']!,
                      style: TextStyle(
                        color: accentOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Text(
                    item['price']! + ' / hari',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: primaryBrown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item['name']!,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: darkAccent,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item['desc']!,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              // Tombol Sewa / Aksi di pop-up
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    _addToCart(item);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'SEWA SEKARANG',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Logika Filter berdasarkan Kategori DAN Search Bar
    final filteredList = costumeList.where((item) {
      final matchesCategory =
          _selectedCategoryIndex == 0 ||
          item['category'] == categories[_selectedCategoryIndex];
      final matchesSearch =
          item['name']!.toLowerCase().contains(_searchQuery) ||
          item['desc']!.toLowerCase().contains(_searchQuery);
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: bgCream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HEADER & NOTIFIKASI
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KitsuRent Closet',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: primaryBrown,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Pilih kostum terbaik untuk event-mu',
                        style: TextStyle(
                          fontSize: 12,
                          color: primaryBrown.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      tooltip: 'Riwayat pesanan',
                      icon: const Icon(Icons.notifications_none_rounded),
                      color: primaryBrown,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RiwayatPage(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 2. NAMA KITSURENT WARNA ORANYE DI ATAS SEARCH BAR
              Text(
                'KitsuRent',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: accentOrange,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),

              // 3. SEARCH BAR YANG BERFUNGSI AKTIF
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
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
                    icon: Icon(Icons.search, color: accentOrange),
                    hintText: 'Cari kostum anime, tradisional, modern...',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                            },
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 4. KATEGORI (Semua, Anime, Formal, Tradisional)
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedCategoryIndex == index;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(categories[index]),
                        selected: isSelected,
                        selectedColor: accentOrange,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : primaryBrown,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategoryIndex = index;
                          });
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected
                                ? Colors.transparent
                                : Colors.grey.shade300,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 5. GRID 2 KOLOM (8 KOTAK) DENGAN GAMBAR DIPERPANJANG KE BAWAH
              filteredList.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          'Kostum tidak ditemukan',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredList.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.65,
                          ),
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        return GestureDetector(
                          onTap: () => _showProductDetail(
                            context,
                            item,
                          ), // MEMUNCULKAN POP-UP KETIKA DIKLIK
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(20),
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
                                // BINGKAI GAMBAR (Diperpanjang ke bawah)
                                Expanded(
                                  flex: 7,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.asset(
                                          item['image'] as String,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  color: Colors.grey.shade200,
                                                  child: Icon(
                                                    Icons.image_not_supported,
                                                    color: Colors.grey.shade400,
                                                  ),
                                                );
                                              },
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
                                              color: Colors.black.withOpacity(
                                                0.6,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              item['category'] as String,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 8,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // DETAIL TEKS & HARGA
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name'] as String,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                              color: primaryBrown,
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item['price'] as String,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 12,
                                                color: primaryBrown,
                                              ),
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: () => _addToCart(item),
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: accentOrange,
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
                          ),
                        );
                      },
                    ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      // 6. BOTTOM NAVIGATION BAR
      bottomNavigationBar: _buildBottomNavBar(),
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
                    color: accentOrange.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.shopping_bag_rounded,
                color: accentOrange,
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
        if (index == 0) {
          Navigator.pop(context);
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
            color: isSelected ? accentOrange : Colors.grey.shade400,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? accentOrange : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
