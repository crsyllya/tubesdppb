import 'package:flutter/material.dart';
import '../admin/dashboard.dart'; // Pastikan path ini benar
import '../penyelenggara/homescreen.dart'; // Pastikan path ini benar
import '../pengunjung/homepage.dart';
import '../auth/signUp.dart'; 
import '../service/api.dart'; // Tambahkan import ini

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "EventEast",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0A2A6B),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Masuk ke akun kamu",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              const SizedBox(height: 35),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 5)),
                  ],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "Email",
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: passController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A2A6B),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          final email = emailController.text.trim();
                          final password = passController.text.trim();

                          if (email.isEmpty || password.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Email dan Password tidak boleh kosong!")),
                            );
                            return;
                          }

                          // 🔥 HTTP REQUEST: LOGIN
                          final response = await ApiService.login(email, password);

                          if (response != null) {
                            // Berhasil Login, cek role dari response API
                            final role = response['user']['role']; 

                            if (role == 'admin') {
                              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AdminHomePage()));
                            } else if (role == 'penyelenggara') {
                              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrganizerHomeScreen()));
                            } else {
                              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
                            }
                          } else {
                            // Gagal Login - SNACKBAR (Requirement)
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Login Gagal! Email/Password salah atau server offline."),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: const Text("Login", style: TextStyle(fontSize: 17, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Belum punya akun? ", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupPage())),
                    child: const Text(
                      "Sign Up",
                      style: TextStyle(color: Color(0xFF0A2A6B), fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}