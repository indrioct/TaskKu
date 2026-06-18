import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // impor firebase authentication untuk buat akun user
import 'package:cloud_firestore/cloud_firestore.dart'; // impor firestore database untuk menyimpan data user
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> { 
  TextEditingController usernameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool isHiddenPassword = true;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold( // kerangka utama
      backgroundColor: const Color(0xFFF4F8FF),
      appBar: AppBar( // header hal
        backgroundColor: const Color(0xFFF4F8FF),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.blue), // tombol back jd biru
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24), // jarak dr tepi layar
          child: Column(
            children: [
              const Icon(
                Icons.person_add_alt_1_rounded,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 20),
              const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Daftar akun baru untuk mulai mencatat tugas',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 30),

              TextField(
                controller: usernameController, // input username
                decoration: InputDecoration(
                  hintText: 'Username',
                  prefixIcon: const Icon(Icons.person_outline),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: emailController, // input email
                decoration: InputDecoration(
                  hintText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: passwordController, // simpan pw
                obscureText: isHiddenPassword,
                decoration: InputDecoration(
                  hintText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),

                  suffixIcon: IconButton(
                    icon: Icon(
                      isHiddenPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() { 
                        isHiddenPassword = !isHiddenPassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton( // daftar akun
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: isLoading ? null : () async {  //jika load tombol tdk bisa diklik               
                    String username = usernameController.text.trim();
                    String email = emailController.text.trim();
                    String password = passwordController.text.trim();

                    setState(() {
                      isLoading = true;
                    });

                    if (username.isEmpty || email.isEmpty || password.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Semua field harus diisi'),
                        ),
                      );
                      return;
                    }

                    if (password.length < 8) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Password minimal 8 karakter'),
                        ),
                      );
                      return;
                    }

                    bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
                    bool hasNumber = password.contains(RegExp(r'[0-9]'));

                    if (!hasUppercase || !hasNumber) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Password harus ada huruf besar dan angka',
                          ),
                        ),
                      );
                      return;
                    }

                    try {
                      await FirebaseAuth.instance //buat akun baru di firebase auth
                          .createUserWithEmailAndPassword(
                            email: email,
                            password: password,
                          );

                      User user = FirebaseAuth.instance.currentUser!;

                      await FirebaseFirestore.instance //simpan data user ke firestore
                          .collection('users')
                          .doc(user.uid)
                          .set({
                            'username': username,
                            'email': email,
                            'uid': user.uid,
                          });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Register Berhasil')),
                      );

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(),
                        ),
                      );

                    } on FirebaseAuthException catch (e) {

                      print("ERROR CODE : ${e.code}");
                      print("ERROR MESSAGE : ${e.message}");

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.message ?? "Terjadi error"),
                        ),
                      );
                    } finally {

                      setState(() {
                      isLoading = false;
                    });
                    }
                    
                  },
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Register',
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
