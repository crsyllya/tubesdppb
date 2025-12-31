import 'package:flutter/material.dart';
import 'create.dart';
import 'detail.dart';

// Warna Utama
const Color kPrimaryColor = Color(0xFF0A2A6B);

// Model Data Event
class EventModel {
  final String id;
  final String title;
  final String date;
  final String location;
  final int participantCount;

  EventModel({
    required this.id,
    required this.title,
    required this.date,
    required this.location,
    required this.participantCount,
  });
}

class OrganizerHomeScreen extends StatefulWidget {
  const OrganizerHomeScreen({super.key});

  @override
  State<OrganizerHomeScreen> createState() => _OrganizerHomeScreenState();
}

class _OrganizerHomeScreenState extends State<OrganizerHomeScreen> {
  // Database Event (Simulasi)
  List<EventModel> _allEvents = [];
  // Data yang Tampil (Hasil Filter/Search)
  List<EventModel> _filteredEvents = [];
  
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchEvents();
    _searchController.addListener(_runFilter);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Logika Pencarian
  void _runFilter() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredEvents = List.from(_allEvents);
      } else {
        _filteredEvents = _allEvents.where((event) {
          return event.title.toLowerCase().contains(query) || 
                 event.location.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  // Simulasi Ambil Data dari Server
  Future<void> _fetchEvents() async {
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _allEvents = [
        EventModel(id: '1', title: 'Summer Music Festival 2026', date: '24 Aug 2026', location: 'Jakarta Convention Center', participantCount: 2500),
        EventModel(id: '2', title: 'Workshop Flutter Pemula', date: '10 Sep 2026', location: 'Online via Zoom', participantCount: 50),
        EventModel(id: '3', title: 'Food Truck Fiesta', date: '05 Oct 2026', location: 'Parkir Timur Senayan', participantCount: 1200),
      ];
      _filteredEvents = List.from(_allEvents);
      _isLoading = false;
    });
  }

  // Simulasi Hapus Data
  Future<void> _deleteEvent(EventModel event) async {
    // Loading Dialog
    showDialog(context: context, barrierDismissible: false, builder: (context) => const Center(child: CircularProgressIndicator(color: kPrimaryColor)));
    
    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() {
      _allEvents.removeWhere((e) => e.id == event.id);
      _runFilter(); // Refresh Tampilan
    });

    if (mounted) Navigator.pop(context); // Tutup Loading
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Event "${event.title}" dihapus'), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Dashboard Organizer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: kPrimaryColor,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari event...',
                prefixIcon: const Icon(Icons.search, color: kPrimaryColor),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
          : _filteredEvents.isEmpty
              ? Center(child: Text('Tidak ada event ditemukan.', style: TextStyle(color: Colors.grey[600])))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _filteredEvents.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) => _buildEventCard(_filteredEvents[index]),
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPrimaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Buat Event', style: TextStyle(color: Colors.white)),
        onPressed: () async {
          // Tunggu Data Balik dari Halaman Tambah
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddEditEventScreen()));
          
          if (result != null && result is EventModel) {
            setState(() {
              _allEvents.add(result);
              _runFilter();
            });
          }
        },
      ),
    );
  }

  // --- WIDGET KARTU EVENT (SUDAH DIPERBAIKI BIAR GAK OVERFLOW) ---
  Widget _buildEventCard(EventModel event) {
    // Pisahkan Tanggal ("24 Aug 2026")
    List<String> dateParts = event.date.split(' ');
    String day = dateParts.isNotEmpty ? dateParts[0] : '?';
    String month = dateParts.length > 1 ? dateParts[1] : 'DATE';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OrganizerEventDetailScreen(event: event))),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. KOTAK TANGGAL
                Container(
                  width: 50,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(color: kPrimaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      Text(month.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: kPrimaryColor)),
                      Text(day, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                
                // 2. INFO EVENT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title, 
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kPrimaryColor),
                        maxLines: 2, 
                        overflow: TextOverflow.ellipsis
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(child: Text(event.location, style: TextStyle(color: Colors.grey[600], fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(4), border: Border.all(color: Colors.orange[100]!)),
                        child: Text('${event.participantCount} Peserta', style: TextStyle(fontSize: 11, color: Colors.orange[800], fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),

                // 3. MENU OPSI
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onSelected: (value) async {
                    if (value == 'edit') {
                      final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddEditEventScreen(eventToEdit: event)));
                      if (result != null && result is EventModel) {
                        setState(() {
                          final index = _allEvents.indexWhere((e) => e.id == event.id);
                          if (index != -1) {
                            _allEvents[index] = result;
                            _runFilter();
                          }
                        });
                      }
                    } else if (value == 'delete') {
                      _showDeleteConfirmation(event);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Edit')])),
                    const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: Colors.red), SizedBox(width: 8), Text('Delete', style: TextStyle(color: Colors.red))])),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(EventModel event) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Event?'),
        content: Text('Yakin ingin menghapus "${event.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () { Navigator.pop(ctx); _deleteEvent(event); },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}