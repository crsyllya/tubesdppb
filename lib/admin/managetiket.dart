import 'package:flutter/material.dart';
import '../models/tiket.dart';
import '../data/global_data.dart';
import '../service/http_helper.dart'; // Import helper

const kPrimaryColor = Color(0xFF0A2A6B);

class ManageTiketPage extends StatefulWidget {
  const ManageTiketPage({super.key});

  @override
  State<ManageTiketPage> createState() => _ManageTiketPageState();
}

class _ManageTiketPageState extends State<ManageTiketPage> {
  List<Tiket> tickets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTickets(); // HTTP Request 1
  }

  // HTTP Request 1: Load tickets (SEDERHANA)
  Future<void> loadTickets() async {
    setState(() => isLoading = true);
    
    final result = await HttpHelper.getRequest(
      endpoint: 'posts?_limit=5',
      context: context,
      successMessage: '✅ Data tiket berhasil dimuat',
      errorMessage: '⚠️ Gagal memuat, menggunakan data lokal',
    );

    setState(() {
      tickets = List.from(allTickets);
      isLoading = false;
    });
  }

  // HTTP Request 2: Approve ticket (SEDERHANA)
  Future<void> approveTicket(Tiket ticket) async {
    final result = await HttpHelper.postRequest(
      endpoint: 'posts',
      body: {
        'ticketId': ticket.id,
        'eventTitle': ticket.eventTitle,
        'buyer': ticket.buyer,
        'action': 'approve_ticket'
      },
      context: context,
      successMessage: '✅ Tiket "${ticket.eventTitle}" berhasil disetujui!',
      errorMessage: '❌ Gagal menyetujui tiket',
    );

    if (result['success'] == true) {
      setState(() {
        ticket.isApproved = true;
      });
    }
  }

  // HTTP Request 3: Refresh tickets
  Future<void> refreshTickets() async {
    final result = await HttpHelper.getRequest(
      endpoint: 'posts?_limit=5',
      context: context,
      successMessage: '✅ Data tiket diperbarui',
    );
    
    // Tetap gunakan data lokal untuk simulasi
  }

  void showTicketDetailBottomSheet(Tiket ticket) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.event),
              title: const Text('Event'),
              subtitle: Text(ticket.eventTitle),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Pembeli'),
              subtitle: Text(ticket.buyer),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle),
              title: const Text('Status'),
              subtitle: Text(ticket.isApproved ? 'DISETUJUI' : 'MENUNGGU'),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('TUTUP'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      showApproveDialog(ticket);
                    },
                    child: const Text('SETUJUI'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void showApproveDialog(Tiket ticket) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Setujui Tiket?'),
        content: Text('Apakah Anda yakin ingin menyetujui tiket untuk "${ticket.eventTitle}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              approveTicket(ticket); // HTTP 2
              refreshTickets(); // HTTP 3
            },
            child: const Text('SETUJUI'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingTickets = tickets.where((t) => !t.isApproved).toList();
    final approvedTickets = tickets.where((t) => t.isApproved).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Manage Tiket"),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Menunggu'),
              Tab(text: 'Disetujui'),
            ],
          ),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  // Tab 1: Pending Tickets
                  GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: pendingTickets.length,
                    itemBuilder: (context, index) {
                      final ticket = pendingTickets[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(ticket.eventTitle),
                              Text(ticket.buyer),
                              ElevatedButton(
                                onPressed: () => showApproveDialog(ticket),
                                child: const Text('APPROVE'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  
                  // Tab 2: Approved Tickets
                  ListView.builder(
                    itemCount: approvedTickets.length,
                    itemBuilder: (context, index) {
                      final ticket = approvedTickets[index];
                      return ListTile(
                        title: Text(ticket.eventTitle),
                        subtitle: Text(ticket.buyer),
                        trailing: const Icon(Icons.verified, color: Colors.green),
                        onTap: () => showTicketDetailBottomSheet(ticket),
                      );
                    },
                  ),
                ],
              ),
      ),
    );
  }
}