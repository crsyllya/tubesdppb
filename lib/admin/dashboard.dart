import 'package:flutter/material.dart';
import '../service/http_helper.dart'; // Import helper
import 'manageuser.dart';
import 'verifyevent.dart';
import 'managetiket.dart';
import '../pages/landing.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  bool isLoading = false;
  List<dynamic> recentEvents = [];

  @override
  void initState() {
    super.initState();
    fetchDashboardData(); // HTTP Request 1
  }

  // HTTP Request 1: Fetch dashboard data
  Future<void> fetchDashboardData() async {
    setState(() => isLoading = true);
    
    final result = await HttpHelper.getRequest(
      endpoint: 'posts?_limit=5',
      context: context,
      successMessage: '✅ Dashboard berhasil dimuat',
    );
    
    if (result['success'] == true) {
      setState(() => recentEvents = result['data'] ?? []);
    }
    
    setState(() => isLoading = false);
  }

  // HTTP Request 2: Update event status
  Future<void> updateEventStatus(int eventId) async {
    await HttpHelper.putRequest(
      endpoint: 'posts/$eventId',
      body: {'status': 'approved'},
      context: context,
      successMessage: '✅ Status event diupdate',
    );
  }

  // HTTP Request 3: Delete event
  Future<void> deleteEvent(int eventId) async {
    await HttpHelper.deleteRequest(
      endpoint: 'posts/$eventId',
      context: context,
      successMessage: '✅ Event dihapus',
    );
    
    setState(() {
      recentEvents.removeWhere((e) => e['id'] == eventId);
    });
  }

  void showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LandingPage()),
                (route) => false,
              );
            },
            child: const Text('LOGOUT'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            const ListTile(
              title: Text('Admin Dashboard'),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Manage Users'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ManageUsersPage()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.verified),
              title: const Text('Verifikasi Event'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VerifyEventPage()),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.confirmation_number),
              title: const Text('Manage Tiket'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ManageTiketPage()),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: showLogoutDialog,
            ),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Event Terbaru',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: recentEvents.length,
                    itemBuilder: (context, index) {
                      final event = recentEvents[index];
                      return ListTile(
                        title: Text(event['title'] ?? 'Event'),
                        subtitle: Text('ID: ${event['id']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteEvent(event['id']), // HTTP 3
                        ),
                        onTap: () => showModalBottomSheet(
                          context: context,
                          builder: (context) => Container(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(event['title'] ?? 'Event', style: const TextStyle(fontSize: 20)),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: () => updateEventStatus(event['id']), // HTTP 2
                                  child: const Text('Approve Event'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}