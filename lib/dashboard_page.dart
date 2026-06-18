import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:task_ku/add_task_page.dart';
import 'package:intl/intl.dart';
import 'my_task_page.dart';
import 'custom_drawer.dart'; // ke menu sidebar

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String username = '';
  String email = '';
  String selectedCategory = 'Semua';

  User? user = FirebaseAuth.instance.currentUser; 

  @override
  void initState() {
    super.initState();
    loadUsername();
  }

  void loadUsername() async { // ambil data user dari firestore
    User? user = FirebaseAuth.instance.currentUser; // mengambil user login

    if (user != null) {
      DocumentSnapshot userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      setState(() {
        username = userData['username'];
        email = userData['email'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FF),

      drawer: const CustomDrawer(), // sidebar

      // ===== APPBAR =====
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),

      // ===== BODY =====
      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [
            // HALO USER
            Text(
              'Halo, $username 👋', // menampilkan nama user yg login
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Yuk Kerjakan Tugasmu Sekarang',
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),

            const SizedBox(height: 25),

            // ==== STATISTIK ====
            StreamBuilder( // update data firestore secara realtime
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user!.uid)
                  .collection('tasks')
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox();
                }

                var allTasks = snapshot.data!.docs;

                int semua = allTasks.length; // jumlah tugas

                int belum = allTasks
                    .where((task) => task['status'] == 'Belum Selesai')
                    .length;

                int progress = allTasks
                    .where((task) => task['status'] == 'Progress')
                    .length;

                int selesai = allTasks
                    .where((task) => task['status'] == 'Selesai')
                    .length;

                return LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = 2;

                    if (constraints.maxWidth > 900) {
                      crossAxisCount = 4;
                    } else if (constraints.maxWidth > 600) {
                      crossAxisCount = 3;
                    }

                    double spacing = 12;

                    double itemWidth =
                        (constraints.maxWidth -
                            (spacing * (crossAxisCount - 1))) /
                        crossAxisCount;

                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: [
                        buildStatBox(
                          width: itemWidth,
                          title: 'Semua Tugas',
                          total: semua.toString(),
                          icon: Icons.assignment,
                          color: Colors.blue,
                        ),
                        buildStatBox(
                          width: itemWidth,
                          title: 'Belum Selesai',
                          total: belum.toString(),
                          icon: Icons.hourglass_empty,
                          color: Colors.redAccent,
                        ),
                        buildStatBox(
                          width: itemWidth,
                          title: 'Progress',
                          total: progress.toString(),
                          icon: Icons.access_time,
                          color: Colors.orangeAccent,
                        ),
                        buildStatBox(
                          width: itemWidth,
                          title: 'Selesai',
                          total: selesai.toString(),
                          icon: Icons.check_circle,
                          color: Colors.green,
                        ),
                      ],
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            // ===== CATEGORY =====
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  buildCategory('Semua'), //filter kategori
                  buildCategory('Belum Selesai'),
                  buildCategory('Progress'),
                  buildCategory('Selesai'),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ==== SHOW ALL ====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                const Text(
                  'Tugas Terbaru',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const TugasSayaPage(),
                      ),
                    );
                  },

                  child: const Text(
                    'Show All',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // ===== TASK =====
            if (user == null)
              const Center(child: Text('User belum login'))
            else
              SizedBox(
                height: 500,
                child: StreamBuilder( // ambil data firestore secara realtime
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .doc(user!.uid)
                      .collection('tasks')
                      .orderBy('createdAt', descending: true) // tugas terbaru di atas
                      .snapshots(),

                  builder: (context, snapshot) {
                    // loading
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    // data kosong
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.assignment_ind_outlined,
                              size: 100,
                              color: Colors.blue,
                            ),

                            SizedBox(height: 20),

                            Text(
                              'Belum ada tugas',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              'Klik tombol + untuk menambahkan tugas baru',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // ambil data task
                    var tasks = snapshot.data!.docs;

                    // filter kategori
                    if (selectedCategory != 'Semua') {
                      tasks = tasks.where((task) {
                        return task['status'] == selectedCategory;
                      }).toList();
                    }

                    // kalau hasil filter kosong
                    if (tasks.isEmpty) {
                      return const Center(
                        child: Text('Tidak ada tugas di kategori ini'),
                      );
                    }

                    // list task
                    return ListView.builder( // daftar tugas
                      itemCount: tasks.length > 3 ? 3 : tasks.length,

                      itemBuilder: (context, index) {
                        var task = tasks[index];

                        return Card( // card tugas
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),

                          elevation: 4,

                          margin: const EdgeInsets.only(bottom: 16),

                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),

                            child: Container(
                              padding: const EdgeInsets.all(18),

                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  //ICON
                                  Container(
                                    padding: const EdgeInsets.all(14),

                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(16),
                                    ),

                                    child: const Icon(
                                      Icons.assignment_outlined,
                                      color: Color.fromARGB(255, 11, 53, 88),
                                      size: 28,
                                    ),
                                  ),

                                  const SizedBox(width: 16),

                                  //ISI TUGAS
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        //NAMA TUGAS
                                        Text(
                                          task['tugas'],
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        //MATKUL + DOSEN
                                        Text(
                                          '${task['matkul']} • ${task['dosen']}',
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 14,
                                          ),
                                        ),

                                        const SizedBox(height: 10),

                                        //DEADLINE
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.calendar_today,
                                              size: 16,
                                              color: Colors.grey,
                                            ),

                                            const SizedBox(width: 6),

                                            Text(
                                              DateFormat(
                                                'dd MMMM yyyy',
                                                'id_ID',
                                              ).format(
                                                DateFormat(
                                                  'dd MMMM yyyy',
                                                ).parse(task['deadline']),
                                              ),

                                              style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  //STATUS
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),

                                    decoration: BoxDecoration(
                                      color: task['status'] == 'Selesai'
                                          ? Colors.green
                                          : task['status'] == 'Progress'
                                          ? Colors.orange
                                          : Colors.redAccent,

                                      borderRadius: BorderRadius.circular(20),
                                    ),

                                    child: Text(
                                      task['status'],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),

      // ===== TOMBOL TAMBAH TUGAS =====
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,

        child: const Icon(Icons.add),

        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTaskPage()),
          );
        },
      ),
    );
  }

  // ===== CATEGORY BUTTON =====
  Widget buildCategory(String title) {
    bool isSelected = selectedCategory == title;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = title;
        });
      },

      child: Container(
        margin: const EdgeInsets.only(right: 10),

        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),

        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,

          borderRadius: BorderRadius.circular(20),
        ),

        child: Text(
          title,

          style: TextStyle(
            color: isSelected ? Colors.white : Colors.blue,

            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget buildStatBox({
    required double width,
    required String title,
    required String total,
    required IconData icon,
    required Color color,
  }) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    total,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
