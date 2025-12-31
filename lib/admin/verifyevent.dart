import 'package:flutter/material.dart';
import '../models/event.dart';
import '../data/global_data.dart';
import '../service/http_helper.dart'; // Import helper

class VerifyEventPage extends StatefulWidget {
  const VerifyEventPage({super.key});

  @override
  State<VerifyEventPage> createState() => _VerifyEventPageState();
}

class _VerifyEventPageState extends State<VerifyEventPage> {
  List<EventModel> events = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadEvents(); // HTTP Request 1
  }

  // HTTP Request 1: Load events
  Future<void> loadEvents() async {
    setState(() => isLoading = true);
    
    await HttpHelper.getRequest(
      endpoint: 'posts?_limit=5',
      context: context,
      successMessage: '✅ Data event berhasil dimuat',
    );
    
    setState(() {
      events = List.from(allEvents);
      isLoading = false;
    });
  }

  // HTTP Request 2: Update verification
  Future<void> updateVerification(EventModel event) async {
    final newStatus = !event.isVerified;
    
    await HttpHelper.putRequest(
      endpoint: 'posts/${event.id}',
      body: {
        'eventId': event.id,
        'verified': newStatus,
      },
      context: context,
      successMessage: newStatus 
        ? '✅ Event "${event.title}" telah diverifikasi!' 
        : '🔄 Verifikasi dibatalkan',
    );
    
    setState(() => event.isVerified = newStatus);
  }

  // HTTP Request 3: Refresh events
  Future<void> refreshEvents() async {
    await HttpHelper.getRequest(
      endpoint: 'posts?_limit=5',
      context: context,
      successMessage: '✅ Data event diperbarui',
    );
  }

  void showVerificationDialog(EventModel event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(event.isVerified ? 'Batalkan Verifikasi?' : 'Verifikasi Event?'),
        content: Text(event.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              updateVerification(event); // HTTP 2
              refreshEvents(); // HTTP 3
            },
            child: Text(event.isVerified ? 'BATALKAN' : 'VERIFIKASI'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Event'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    title: Text(event.title),
                    subtitle: Text(event.location),
                    trailing: event.isVerified
                        ? const Icon(Icons.verified, color: Colors.green)
                        : const Icon(Icons.pending, color: Colors.orange),
                    onTap: () => showModalBottomSheet(
                      context: context,
                      builder: (context) => Container(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.network(event.image, height: 150),
                            const SizedBox(height: 20),
                            Text(event.title, style: const TextStyle(fontSize: 20)),
                            Text(event.date),
                            Text(event.location),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                showVerificationDialog(event);
                              },
                              child: Text(event.isVerified ? 'BATALKAN' : 'VERIFIKASI'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}