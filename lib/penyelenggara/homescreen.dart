import 'package:flutter/material.dart';
import '../service/api.dart';
import '../models/event.dart'; 
import 'create.dart';
import 'detail.dart';

const Color kPrimaryColor = Color(0xFF0A2A6B);

class OrganizerHomeScreen extends StatefulWidget {
  const OrganizerHomeScreen({super.key});

  @override
  State<OrganizerHomeScreen> createState() => _OrganizerHomeScreenState();
}

class _OrganizerHomeScreenState extends State<OrganizerHomeScreen> {
  List<EventModel> _allEvents = [];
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

  // Fungsi Filter Search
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

  // 🔥 GET REQUEST: Ambil data dari Server
  Future<void> _fetchEvents() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      final events = await ApiService.fetchEvents();
      if (mounted) {
        setState(() {
          _allEvents = events;
          _filteredEvents = List.from(_allEvents);
          _isLoading = false;
        });
        // Debugging: Cek apakah data masuk
        print("Data Berhasil Dimuat: ${_allEvents.length} event");
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        print("Error di HomeScreen: $e");
      }
    }
  }

  // 🔥 DELETE REQUEST: Hapus data di Server
  Future<void> _deleteEvent(EventModel event) async {
    showDialog(
      context: context, 
      barrierDismissible: false, 
      builder: (context) => const Center(child: CircularProgressIndicator(color: kPrimaryColor))
    );
    
    bool success = await ApiService.deleteEvent(event.id);

    if (mounted) Navigator.pop(context); 

    if (success) {
      setState(() {
        _allEvents.removeWhere((e) => e.id == event.id);
        _runFilter();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Event "${event.title}" berhasil dihapus'), backgroundColor: Colors.green)
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus event dari server'), backgroundColor: Colors.red)
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Dashboard Organizer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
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
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('Tidak ada event ditemukan.', style: TextStyle(color: Colors.grey[600])),
                      TextButton(onPressed: _fetchEvents, child: const Text("Refresh")),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _fetchEvents,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredEvents.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) => _buildEventCard(_filteredEvents[index]),
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPrimaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Buat Event', style: TextStyle(color: Colors.white)),
        onPressed: () async {
          final result = await Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => const AddEditEventScreen())
          );
          if (result == true) _fetchEvents();
        },
      ),
    );
  }

  Widget _buildEventCard(EventModel event) {
    // Logika parsing tanggal agar tidak crash jika format berbeda
    List<String> dateParts = event.date.split(' ');
    String day = dateParts.isNotEmpty ? dateParts[0] : '?';
    String month = dateParts.length > 1 ? dateParts[1] : 'EVENT';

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
          onTap: () => Navigator.push(
            context, 
            MaterialPageRoute(builder: (context) => OrganizerEventDetailScreen(event: event))
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Kalender Mini
                Container(
                  width: 55,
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
                // Informasi Event
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kPrimaryColor), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(child: Text(event.location, style: TextStyle(color: Colors.grey[600], fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ],
                      ),
                    ],
                  ),
                ),
                // Tombol Aksi (Edit/Delete)
                PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => AddEditEventScreen(eventToEdit: event)));
                      if (result == true) _fetchEvents();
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