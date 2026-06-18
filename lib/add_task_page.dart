import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({super.key});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  // simpan input tugas
  TextEditingController matkulController = TextEditingController();
  TextEditingController tugasController = TextEditingController();
  TextEditingController dosenController = TextEditingController();
  TextEditingController deskripsiController = TextEditingController();
  TextEditingController deadlineController = TextEditingController();

  // function pilih tanggal
  Future<void> pickDate() async {
    DateTime? pickedDate = await showDatePicker( // pop up kalender
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) { // jika pilih tanggal
      setState(() {
        deadlineController.text = // masuk ke deadline
            DateFormat('dd MMMM yyyy', 'en_US',).format(pickedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FF),

      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tambah Tugas',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Isi detail tugas baru kamu',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        toolbarHeight: 58,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue, Color(0xFF64B5F6)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 4,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MATKUL
            const _FieldLabel(label: 'Mata Kuliah', color: Colors.blue),
            const SizedBox(height: 6),
            _buildTextField(
              controller: matkulController,
              hint: 'Contoh: Pemrograman Web, Desain Kreatif Aplikasi...',
              icon: Icons.menu_book_rounded,
              iconColor: const Color(0xFF3B5BFF),
              iconBg: const Color(0xFFEEF1FF),
              focusColor: const Color(0xFF3B5BFF),
            ),

            const SizedBox(height: 10),

            // TUGAS
            const _FieldLabel(label: 'Nama Tugas', color: Colors.blue),
            const SizedBox(height: 6),
            _buildTextField(
              controller: tugasController,
              hint: 'Contoh: UAS, Laporan Praktikum, Quiz 3...',
              icon: Icons.assignment_rounded,
              iconColor: const Color(0xFF7C3AED),
              iconBg: const Color(0xFFF3EEFF),
              focusColor: const Color(0xFF7C3AED),
            ),

            const SizedBox(height: 10),

            // DOSEN
            const _FieldLabel(label: 'Nama Dosen', color: Colors.blue),
            const SizedBox(height: 6),
            _buildTextField(
              controller: dosenController,
              hint: 'Nama dosen pengampu...',
              icon: Icons.person_rounded,
              iconColor: const Color(0xFF0D9373),
              iconBg: const Color(0xFFE6FBF5),
              focusColor: const Color(0xFF0D9373),
            ),

            const SizedBox(height: 14),

            // ── DIVIDER ──
            const Divider(color: Color(0xFFE8EDF8), thickness: 1),
            const SizedBox(height: 8),

            // ── SECTION LABEL: Detail Tugas ──
            const _SectionLabel(text: 'Detail Tugas'),
            const SizedBox(height: 12),

            // DESKRIPSI
            const _FieldLabel(label: 'Deskripsi Tugas', color: Colors.blue),
            const SizedBox(height: 6),
            _buildTextField(
              controller: deskripsiController,
              hint: 'Tulis deskripsi, instruksi, atau catatan tugas di sini...',
              icon: Icons.notes_rounded,
              iconColor: const Color(0xFF5A6A8A),
              iconBg: const Color(0xFFF1F3F8),
              focusColor: const Color(0xFF3B5BFF),
              maxLines: 2,
            ),

            const SizedBox(height: 14),

            // DEADLINE
            const _FieldLabel(label: 'Deadline', color: Colors.blue),
            const SizedBox(height: 6),
            TextField(
              controller: deadlineController,
              readOnly: true,
              onTap: pickDate,
              style: const TextStyle(fontSize: 15, color: Color(0xFF1E2640)),
              decoration: InputDecoration(
                hintText: 'Pilih tanggal deadline...',
                hintStyle: const TextStyle(
                  color: Color(0xFFB8C4DC),
                  fontSize: 14,
                ),
                prefixIcon: Container(
                  margin: const EdgeInsets.all(8),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_today_rounded,
                    color: Color(0xFFE07B2A),
                    size: 18,
                  ),
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE2E8F5),
                    width: 1.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE2E8F5),
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFFE07B2A),
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),
            // TOMBOL SIMPAN
            SizedBox(
              width: double.infinity,
              height: 48,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.blue, Color(0xFF64B5F6)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.save_rounded, color: Colors.white),
                  label: const Text(
                    'Simpan Tugas',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                  onPressed: () async {
                    String matkul = matkulController.text.trim();
                    String tugas = tugasController.text.trim();
                    String dosen = dosenController.text.trim();
                    String deskripsi = deskripsiController.text.trim();
                    String deadline = deadlineController.text.trim();

                    if (matkul.isEmpty ||
                        tugas.isEmpty ||
                        dosen.isEmpty ||
                        deadline.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Harap Isi Semua Data Penting'),
                        ),
                      );
                      return;
                    }

                    try {
                      User? user = FirebaseAuth.instance.currentUser;

                      await FirebaseFirestore.instance // akses firestore
                          .collection('users') // masuk ke koleksi users
                          .doc(user!.uid) // user yg login
                          .collection('tasks') 
                          .add({ // tambah doc baru
                            'matkul': matkul,
                            'tugas': tugas,
                            'dosen': dosen,
                            'deskripsi': deskripsi,
                            'deadline': deadline,
                            'status': 'Belum Selesai',
                            'createdAt': Timestamp.now(), // waktu tambah tugas
                          });

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tugas berhasil disimpan'),
                        ),
                      );

                      Navigator.pop(context);
                    } catch (e) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text('Eror: $e')));

                      print(e);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Membuat TextField dengan tampilan yang konsisten
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color focusColor,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 15, color: Color(0xFF1E2640)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFFB8C4DC), fontSize: 14),
        prefixIcon: Container(
          margin: const EdgeInsets.all(10),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F5), width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F5), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: focusColor, width: 1.5),
        ),
      ),
    );
  }
}

// Widget judul section pada form
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: Color(0xFF9EA8C0),
        letterSpacing: 1.0,
      ),
    );
  }
}

// Widget label untuk kolom input
class _FieldLabel extends StatelessWidget {
  final String label;
  final Color color;
  const _FieldLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 0.6,
      ),
    );
  }
}
