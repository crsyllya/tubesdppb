import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../data/global_data.dart';
import '../widgets/event_card.dart';
import '../service/api.dart';
import 'detail.dart';
import 'riwayat.dart';
import 'wishlist.dart';
import '../auth/login.dart'; 

const kPrimaryColor = Color(0xFF0A2A6B);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isLoading = false;
  bool hasLoadedFromApi = false;

  @override
  void initState() {
    super.initState();
    // 🔥 Memanggil data dari API saat halaman pertama kali dibuka
    loadEventsFromApi();
  }

  // 🔥 FUNGSI HTTP GET: Mengambil data event dari Server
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

      if (events.isEmpty) {
        print('📌 Menggunakan data lokal karena API kosong atau server belum siap');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        hasLoadedFromApi = true;
      });
      print('❌ Gagal memuat dari API: $e');
    }
  }

  // 🔥 FUNGSI DIALOG: Syarat tugas penggunaan Dialog/Pop-up
  void _showLogoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // User harus pilih salah satu tombol
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text("Konfirmasi Keluar"),
          content: const Text("Apakah kamu yakin ingin keluar dari aplikasi?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                // Menuju halaman login dan menghapus semua tumpukan halaman sebelumnya
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()), 
                  (route) => false,
                );
              },
              child: const Text("Keluar", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  // WIDGET HELPER: Untuk item di menu Sidebar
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

  // FUNGSI: Logika beli tiket (Menggunakan Snackbar)
  void _buyTicket(event) {
    if (riwayatPembelian.any((e) => e.title == event.title)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tiket ${event.title} sudah ada di riwayat!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      riwayatPembelian.insert(0, event);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Tiket ${event.title} berhasil dibeli!'),
        backgroundColor: Colors.green,
        action: SnackBarAction(
          label: 'Lihat',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatPembelianPage()));
          },
        ),
      ),
    );
  }

  // FUNGSI: Tambah ke wishlist
  void _addToWishlist(event) {
    if (wishlist.any((e) => e.title == event.title)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${event.title} sudah di Wishlist!'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() {
      wishlist.add(event);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❤️ ${event.title} ditambah ke Wishlist!'), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        elevation: 0,
        title: const Text(
          "Eventeast",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
            ),
        ],
      ),

      // SIDEBAR (DRAWER)
      drawer: ClipRRect(
        borderRadius: const BorderRadius.only(topRight: Radius.circular(25), bottomRight: Radius.circular(25)),
        child: Drawer(
          backgroundColor: kPrimaryColor,
          child: Column(
            children: [
              // HEADER SIDEBAR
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
                    Text("EventEast", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text("Temukan Event Favoritmu", style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),

              // LIST MENU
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
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const RiwayatPembelianPage()));
                      },
                    ),
                    _menuItem(
                      icon: Icons.favorite,
                      text: "Wishlist",
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistPage()));
                      },
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: Colors.white54),
                    _menuItem(
                      icon: Icons.logout,
                      text: "Keluar",
                      onTap: () {
                        Navigator.pop(context); // Tutup Sidebar
                        _showLogoutDialog();    // Tampilkan Dialog
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      // BODY (GRID VIEW) - Syarat tugas List/Grid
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
                Navigator.push(context, MaterialPageRoute(builder: (_) => EventDetailPage(event: event)));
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