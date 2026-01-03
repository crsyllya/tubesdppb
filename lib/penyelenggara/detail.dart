import 'package:flutter/material.dart';
import '../service/api.dart';
import '../models/event.dart';
import 'create.dart';

const Color kPrimaryColor = Color(0xFF0A2A6B);

class OrganizerEventDetailScreen extends StatefulWidget {
  final EventModel event;

  const OrganizerEventDetailScreen({super.key, required this.event});

  @override
  State<OrganizerEventDetailScreen> createState() => _OrganizerEventDetailScreenState();
}

class _OrganizerEventDetailScreenState extends State<OrganizerEventDetailScreen> {
  // Gunakan local variabel agar bisa diupdate jika user melakukan Edit
  late EventModel currentEvent;

  @override
  void initState() {
    super.initState();
    currentEvent = widget.event;
  }

  // 🔥 FUNGSI DELETE DENGAN DIALOG (Requirement Tugas)
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Hapus Event?'),
        content: Text('Apakah kamu yakin ingin menghapus event "${currentEvent.title}"? Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx); // Tutup dialog
              
              // Tampilkan loading snackbar
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Sedang menghapus event...")),
              );

              // 🚀 HTTP REQUEST: DELETE
              bool success = await ApiService.deleteEvent(currentEvent.id);

              if (success) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Event berhasil dihapus"), backgroundColor: Colors.green),
                  );
                  // Kembali ke Homescreen dan beri sinyal untuk refresh list
                  Navigator.pop(context, true); 
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Gagal menghapus event dari server"), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Ya, Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // HEADER DENGAN GAMBAR/ICON
          SliverAppBar(
            expandedHeight: 250.0,
            pinned: true,
            backgroundColor: kPrimaryColor,
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              // TOMBOL EDIT
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AddEditEventScreen(eventToEdit: currentEvent)),
                  );
                  
                  // Jika hasil edit disimpan, update tampilan detail
                  if (result != null && result is EventModel) {
                    setState(() {
                      currentEvent = result;
                    });
                  }
                },
              ),
              // TOMBOL HAPUS
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.white),
                onPressed: _confirmDelete,
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: kPrimaryColor),
                  const Icon(Icons.event_available, size: 120, color: Colors.white10),
                  Positioned(
                    bottom: 20, left: 20, right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(4)),
                          child: const Text('ORGANIZER VIEW', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentEvent.title,
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Colors.white70, size: 14),
                            const SizedBox(width: 4),
                            Text(currentEvent.location, style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // KONTEN DETAIL
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // STATISTIK REAL-TIME (Simulasi)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statItem('Total Peserta', '${currentEvent.participantCount}'),
                        Container(width: 1, height: 40, color: Colors.grey[300]),
                        _statItem('Status Event', 'Aktif'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  const Text('Waktu Pelaksanaan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_month, color: kPrimaryColor, size: 20),
                      const SizedBox(width: 10),
                      Text(currentEvent.date, style: const TextStyle(fontSize: 15)),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  const Text('Deskripsi Event', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor)),
                  const SizedBox(height: 8),
                  Text(
                    'Selamat datang di dashboard manajemen event "${currentEvent.title}". '
                    'Sebagai penyelenggara, kamu bisa memantau jumlah peserta dan melakukan perubahan data jika diperlukan. '
                    'Pastikan lokasi di ${currentEvent.location} sudah siap sesuai jadwal.',
                    style: TextStyle(fontSize: 14, height: 1.6, color: Colors.grey[800]),
                  ),
                  const SizedBox(height: 40),
                  
                  // Tombol Tambahan untuk Syarat Dialog/BottomSheet (Opsional)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (context) => Container(
                            padding: const EdgeInsets.all(20),
                            height: 150,
                            child: const Column(
                              children: [
                                Text("Panduan Penyelenggara", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                SizedBox(height: 10),
                                Text("Pastikan kamu melakukan check-in peserta saat hari H acara berlangsung."),
                              ],
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.info_outline),
                      label: const Text("Lihat Panduan"),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kPrimaryColor)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }
}