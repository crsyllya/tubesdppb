import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../data/global_data.dart';
import '../widgets/event_card.dart';
import '../service/api.dart';
import 'detail.dart';
import 'riwayat.dart';
import 'wishlist.dart';

const kPrimaryColor = Color(0xFF0A2A6B);

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isLoading = false;
  bool hasLoadedFromApi = false;

  @override
  void initState() {
    super.initState();
    // 🔥 HTTP GET REQUEST - Fetch events saat app start
    loadEventsFromApi();
  }

  // 🔥 HTTP REQUEST #1: GET Events
  Future<void> loadEventsFromApi() async {
    setState(() {
      isLoading = true;
    });

    try {
      final events = await ApiService.fetchEvents();
      
      setState(() {
        hasLoadedFromApi = true;
        isLoading = false;
      });

      // Jika API mengembalikan data, kita bisa update eventList
      // Tapi karena pakai dummy API, kita tetap pakai data local
      if (events.isEmpty) {
        print('📌 Using local event data (API returned empty)');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        hasLoadedFromApi = true;
      });
      print('❌ Failed to load from API: $e');
    }
  }

  // MENU ITEM
  Widget _menuItem({
    required IconData icon,
    required String text,
    required Function() onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white, size: 26),
      title: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  // FUNGSI UNTUK MEMBELI TIKET
  void _buyTicket(event) {
    if (riwayatPembelian.any((e) => e.title == event.title)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tiket ${event.title} sudah dibeli sebelumnya!'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      riwayatPembelian.insert(0, event);
    });

    print('DEBUG: Tiket berhasil ditambahkan! Total: ${riwayatPembelian.length}'); // Debug

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Tiket ${event.title} berhasil dibeli!'),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: 'Lihat',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatPembelianPage()),
            );
          },
        ),
      ),
    );
  }

  // FUNGSI UNTUK MENAMBAHKAN KE WISHLIST
  void _addToWishlist(event) {
    if (wishlist.any((e) => e.title == event.title)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${event.title} sudah ada di Wishlist!'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      wishlist.add(event);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❤️ ${event.title} ditambahkan ke Wishlist!'),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.red,
        action: SnackBarAction(
          label: 'Lihat',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WishlistPage()),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        title: const Text(
          "Eventeast",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),

      // SIDEBAR
      drawer: ClipRRect(
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
        child: Drawer(
          backgroundColor: kPrimaryColor,
          child: Column(
            children: [
              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: const Column(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.event, size: 40, color: kPrimaryColor),
                    ),
                    SizedBox(height: 12),
                    Text(
                      "EventEast",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Temukan Event Favoritmu",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // MENU LIST
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _menuItem(
                      icon: Icons.home,
                      text: "Home",
                      onTap: () => Navigator.pop(context),
                    ),
                    _menuItem(
                      icon: Icons.receipt_long,
                      text: "Riwayat Tiket",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const RiwayatPembelianPage()),
                        );
                      },
                    ),
                    _menuItem(
                      icon: Icons.favorite,
                      text: "Wishlist",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const WishlistPage()),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: Colors.white54),
                    _menuItem(
                      icon: Icons.logout,
                      text: "Keluar",
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // GRID EVENT
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.58,
          ),
          itemCount: eventList.length,
          itemBuilder: (context, index) {
            final event = eventList[index];
            return EventCard(
              event: event,
              onViewDetail: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventDetailPage(event: event),
                  ),
                );
              },
              onBuyTicket: () => _buyTicket(event),
              onAddWishlist: () => _addToWishlist(event),
              textColor: Colors.white,
            );
          },
        ),
      ),
    );
  }
}