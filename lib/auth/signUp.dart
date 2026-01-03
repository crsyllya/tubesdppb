import 'package:flutter/material.dart';
import '../service/api.dart'; 
import '../auth/login.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmPassController = TextEditingController();

  bool obscurePass = true;
  bool obscureConfirm = true;
  String selectedRole = "pengunjung"; 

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
              const Text("EventEast", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF0A2A6B))),
              const SizedBox(height: 10),
              const Text("Buat akun baru kamu", style: TextStyle(color: Colors.grey, fontSize: 15)),
              const SizedBox(height: 35),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, 5))],
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: usernameController,
                      decoration: InputDecoration(labelText: "Username", prefixIcon: const Icon(Icons.person_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(labelText: "Email", prefixIcon: const Icon(Icons.email_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: passController,
                      obscureText: obscurePass,
                      decoration: InputDecoration(
                        labelText: "Password",
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(icon: Icon(obscurePass ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => obscurePass = !obscurePass)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: confirmPassController,
                      obscureText: obscureConfirm,
                      decoration: InputDecoration(
                        labelText: "Konfirmasi Password",
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(icon: Icon(obscureConfirm ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => obscureConfirm = !obscureConfirm)),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 18),
                    DropdownButtonFormField<String>(
                      value: selectedRole,
                      decoration: InputDecoration(labelText: "Daftar sebagai", prefixIcon: const Icon(Icons.person), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                      items: const [
                        DropdownMenuItem(value: "pengunjung", child: Text("Pengunjung")),
                        DropdownMenuItem(value: "penyelenggara", child: Text("Penyelenggara")),
                      ],
                      onChanged: (value) => setState(() => selectedRole = value!),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0A2A6B), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          final username = usernameController.text.trim();
                          final email = emailController.text.trim();
                          final pass = passController.text.trim();
                          final confirm = confirmPassController.text.trim();

                          if (pass != confirm) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password tidak cocok!")));
                            return;
                          }

                          // 🔥 HTTP REQUEST: SIGNUP
                          bool success = await ApiService.signup(username, email, pass, selectedRole);

                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil mendaftar! Silakan Login."), backgroundColor: Colors.green));
                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal mendaftar. Email mungkin sudah ada."), backgroundColor: Colors.red));
                          }
                        },
                        child: const Text("Sign Up", style: TextStyle(fontSize: 17, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Sudah punya akun? ", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage())),
                    child: const Text("Login", style: TextStyle(color: Color(0xFF0A2A6B), fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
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