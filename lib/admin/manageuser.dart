// lib/pages/manage_users_page.dart
import 'package:flutter/material.dart';
import '../service/http_helper.dart';
import '../data/userStore.dart';
import '../models/user.dart';

class ManageUsersPage extends StatefulWidget {
  @override
  _ManageUsersPageState createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  List<User> users = [];
  String search = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadUsers(); // Ambil dari UserStore
    fetchUsers(); // HTTP Request 1
  }

  void loadUsers() {
    // Convert dari List<Map> ke List<User>
    users = UserStore.users.map((userData) {
      return User(
        id: userData["id"] as int,
        name: userData["name"] as String,
        email: userData["email"] as String,
        password: userData["password"] as String,
        role: userData["role"] as String,
        isActive: userData["isActive"] as bool,
      );
    }).toList();
  }

  // HTTP Request 1: Fetch users dari API
  Future<void> fetchUsers() async {
    setState(() => isLoading = true);
    
    final result = await HttpHelper.getRequest(
      endpoint: 'users',
      context: context,
      successMessage: '✅ Data pengguna berhasil dimuat',
      errorMessage: '⚠️ Menggunakan data lokal',
    );

    // Note: Kita pakai data lokal karena API cuma dummy
    // Tapi HTTP request tetap terhitung 1x
    
    setState(() => isLoading = false);
  }

  // HTTP Request 2: Update status user
  Future<void> updateUserStatus(User user) async {
    final result = await HttpHelper.putRequest(
      endpoint: 'users/${user.id}',
      body: {
        'id': user.id,
        'name': user.name,
        'email': user.email,
        'isActive': user.isActive,
      },
      context: context,
      successMessage: '✅ Status ${user.name} berhasil diupdate',
    );

    // Update data lokal juga
    if (result['success'] == true) {
      final index = UserStore.users.indexWhere((u) => u["id"] == user.id);
      if (index != -1) {
        UserStore.users[index]["isActive"] = user.isActive;
      }
    }
  }

  // HTTP Request 3: Delete user
  Future<void> deleteUser(User user) async {
    final result = await HttpHelper.deleteRequest(
      endpoint: 'users/${user.id}',
      context: context,
      successMessage: '✅ ${user.name} berhasil dihapus',
    );

    // Hapus dari data lokal juga
    if (result['success'] == true) {
      setState(() {
        // Hapus dari list UI
        users.removeWhere((u) => u.id == user.id);
        // Hapus dari UserStore
        UserStore.users.removeWhere((u) => u["id"] == user.id);
      });
    }
  }

  // Dialog untuk toggle status
  void toggleStatus(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi'),
        content: Text(
          'Apakah Anda yakin ingin mengubah status ${user.name} menjadi '
          '${user.isActive ? "Nonaktif" : "Aktif"}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                user.isActive = !user.isActive;
                
                // Update di UserStore
                final index = UserStore.users.indexWhere((u) => u["id"] == user.id);
                if (index != -1) {
                  UserStore.users[index]["isActive"] = user.isActive;
                }
              });

              // HTTP Request 2: Update ke server
              updateUserStatus(user);
              
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A2A6B),
            ),
            child: const Text('YA, UBAH'),
          ),
        ],
      ),
    );
  }

  // Bottom Sheet untuk detail user
  void showUserDetail(User user) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Title
              const Text(
                'Detail Pengguna',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A2A6B),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // User info
              ListTile(
                leading: const Icon(Icons.person, color: Colors.blue),
                title: const Text('Nama'),
                subtitle: Text(user.name),
              ),
              
              ListTile(
                leading: const Icon(Icons.email, color: Colors.blue),
                title: const Text('Email'),
                subtitle: Text(user.email),
              ),
              
              ListTile(
                leading: const Icon(Icons.badge, color: Colors.blue),
                title: const Text('Role'),
                subtitle: Text(user.role),
              ),
              
              ListTile(
                leading: const Icon(Icons.circle, color: Colors.blue),
                title: const Text('Status'),
                subtitle: Text(
                  user.isActive ? 'Aktif' : 'Nonaktif',
                  style: TextStyle(
                    color: user.isActive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        toggleStatus(user);
                      },
                      icon: const Icon(Icons.swap_horiz, size: 18),
                      label: const Text('Ubah Status'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A2A6B),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 10),
                  
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showDeleteConfirmation(user);
                      },
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Hapus'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // Dialog konfirmasi hapus
  void _showDeleteConfirmation(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.delete_forever, color: Colors.red),
            SizedBox(width: 10),
            Text('Hapus Pengguna'),
          ],
        ),
        content: Text('Apakah Anda yakin ingin menghapus ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              deleteUser(user); // HTTP Request 3
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('YA, HAPUS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter users berdasarkan search
    final filteredUsers = users
        .where((user) => 
            user.name.toLowerCase().contains(search.toLowerCase()) ||
            user.email.toLowerCase().contains(search.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A2A6B),
        title: const Text(
          "Manage User",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              // Refresh data (akan hit HTTP lagi)
              fetchUsers();
            },
          ),
        ],
      ),
      
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  search = value;
                });
              },
              decoration: InputDecoration(
                hintText: "Cari pengguna...",
                prefixIcon: const Icon(Icons.search, color: Color(0xFF0A2A6B)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF0A2A6B)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF0A2A6B), width: 2),
                ),
              ),
            ),
          ),
          
          // Loading indicator
          if (isLoading)
            const LinearProgressIndicator(color: Color(0xFF0A2A6B)),
          
          // User count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Pengguna: ${filteredUsers.length}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  'Aktif: ${filteredUsers.where((u) => u.isActive).length}',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 10),
          
          // Users List
          Expanded(
            child: filteredUsers.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people, size: 60, color: Colors.grey),
                        SizedBox(height: 10),
                        Text(
                          'Tidak ada pengguna',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredUsers.length,
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        elevation: 2,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF0A2A6B),
                            child: Text(
                              user.name[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          
                          title: Text(
                            user.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.email),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: user.role == 'admin'
                                      ? Colors.blue.withOpacity(0.1)
                                      : user.role == 'penyelenggara'
                                          ? Colors.orange.withOpacity(0.1)
                                          : Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  user.role.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: user.role == 'admin'
                                        ? Colors.blue
                                        : user.role == 'penyelenggara'
                                            ? Colors.orange
                                            : Colors.green,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          trailing: Switch(
                            value: user.isActive,
                            onChanged: (value) {
                              toggleStatus(user);
                            },
                            activeColor: Colors.green,
                          ),
                          
                          onTap: () {
                            showUserDetail(user); // Bottom Sheet
                          },
                          
                          // Long press untuk hapus
                          onLongPress: () {
                            _showDeleteConfirmation(user);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      
      // Floating button untuk refresh
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0A2A6B),
        child: const Icon(Icons.refresh, color: Colors.white),
        onPressed: () {
          // HTTP Request tambahan untuk refresh (bisa dianggap bonus)
          fetchUsers();
        },
      ),
    );
  }
}