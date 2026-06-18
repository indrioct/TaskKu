import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'add_task_page.dart';
import 'custom_drawer.dart';
import 'package:intl/intl.dart';

class TugasSayaPage extends StatefulWidget {
  const TugasSayaPage({super.key});

  @override
  State<TugasSayaPage> createState() => _TugasSayaPageState();
}

class _TugasSayaPageState extends State<TugasSayaPage> {
  String selectedCategory = 'Semua';
  String searchQuery = '';
  String selectedSort = 'Filter';

  String username = '';
  String email = '';

  User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    loadUsername();
  }

  void loadUsername() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) { // ambil data dr firestore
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

      drawer: const CustomDrawer(),

      // ===== APPBAR =====
      appBar: AppBar(
        title: const Text('Tugas Saya'),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),

      // ===== BODY =====
      body: Padding(
        padding: const EdgeInsets.all(20),

        child: ListView(
          children: [
            // TITLE
            Text(
              'Halo, $username 👋',

              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Yuk Kelola Tugasmu Sekarang',

              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                //SEARCH
                Expanded(
                  flex: 3,

                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),

                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value.toLowerCase();
                        });
                      },

                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.black54,
                          size: 22,
                        ),
                        hintText: 'Cari tugas...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                //DROPDOWN
                Expanded(
                  flex: 2,

                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),

                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,

                        value: selectedSort,

                        items: const [
                          DropdownMenuItem(
                            value: 'Filter',
                            child: Text('Filter'),
                          ),
                          DropdownMenuItem(
                            value: 'Deadline Terdekat',
                            child: Text('Deadline Terdekat'),
                          ),
                          DropdownMenuItem(
                            value: 'Deadline Terjauh',
                            child: Text('Deadline Terjauh'),
                          ),
                          DropdownMenuItem(
                            value: 'Terbaru Ditambahkan',
                            child: Text('Terbaru Ditambahkan'),
                          ),
                          DropdownMenuItem(
                            value: 'Terlama Ditambahkan',
                            child: Text('Terlama Ditambahkan'),
                          ),
                        ],

                        onChanged: (value) {
                          setState(() {
                            selectedSort = value!;
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // CATEGORY
            SizedBox(
              height: 40,

              child: ListView(
                scrollDirection: Axis.horizontal,

                children: [
                  buildCategory('Semua'),
                  buildCategory('Belum Selesai'),
                  buildCategory('Progress'),
                  buildCategory('Selesai'),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // TASK LIST
            StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user!.uid)
                  .collection('tasks')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 100),

                      child: Text(
                        'Belum ada tugas',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  );
                }

                var tasks = snapshot.data!.docs;

                // SEARCH
                if (searchQuery.isNotEmpty) {
                  tasks = tasks.where((task) {
                    String tugas = task['tugas'].toString().toLowerCase();

                    String matkul = task['matkul'].toString().toLowerCase();

                    return tugas.contains(searchQuery) ||
                        matkul.contains(searchQuery);
                  }).toList();
                }

                // FILTER
                if (selectedCategory != 'Semua') {
                  tasks = tasks.where((task) {
                    return task['status'] == selectedCategory;
                  }).toList();
                }

                //SORTING
                if (selectedSort == 'Deadline Terdekat') {
                  tasks = tasks.where((task) {
                    return task['status'] != 'Selesai';
                  }).toList();

                  tasks.sort((a, b) {
                    DateTime dateA = DateFormat(
                      'dd MMMM yyyy',
                      'en_US',
                    ).parse(a['deadline']);

                    DateTime dateB = DateFormat(
                      'dd MMMM yyyy',
                      'en_US',
                    ).parse(b['deadline']);

                    return dateA.compareTo(dateB);
                  });
                } else if (selectedSort == 'Deadline Terjauh') {
                  tasks = tasks.where((task) {
                    return task['status'] != 'Selesai';
                  }).toList();

                  tasks.sort((a, b) {
                    DateTime dateA = DateFormat(
                      'dd MMMM yyyy',
                      'en_US',
                    ).parse(a['deadline']);

                    DateTime dateB = DateFormat(
                      'dd MMMM yyyy',
                      'en_US',
                    ).parse(b['deadline']);

                    return dateB.compareTo(dateA);
                  });
                } else if (selectedSort == 'Terbaru Ditambahkan') {
                  tasks.sort(
                    (a, b) => (b['createdAt'] as Timestamp).compareTo(
                      a['createdAt'] as Timestamp,
                    ),
                  );
                } else if (selectedSort == 'Terlama Ditambahkan') {
                  tasks.sort(
                    (a, b) => (a['createdAt'] as Timestamp).compareTo(
                      b['createdAt'] as Timestamp,
                    ),
                  );
                }

                if (tasks.isEmpty) {
                  if (selectedSort == 'Deadline Terdekat' ||
                      selectedSort == 'Deadline Terjauh') {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 32,
                        ),

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,

                          children: [
                            Container(
                              width: 120,
                              height: 120,

                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),

                              child: const Icon(
                                Icons.assignment_turned_in_rounded,
                                size: 60,
                                color: Colors.blue,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Keren! 🎉',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 8),

                            const Text(
                              'Semua tugas sudah selesai',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 100),
                      child: Text(
                        'Tidak ada tugas',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: tasks.length,
                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),

                  itemBuilder: (context, index) {
                    var task = tasks[index];

                    return Card(
                      elevation: 4,

                      margin: const EdgeInsets.only(bottom: 18),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),

                        onTap: () { // klik card tugas
                          showDialog(
                            context: context,

                            builder: (context) {
                              return Dialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),

                                child: Padding(
                                  padding: const EdgeInsets.all(20),

                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,

                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      // TITLE
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,

                                        children: [
                                          const Text(
                                            'Detail Tugas',

                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          IconButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },

                                            icon: const Icon(Icons.close),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 15),

                                      // NAMA TUGAS
                                      Text(
                                        task['tugas'],

                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      const SizedBox(height: 15),

                                      // MATKUL
                                      Container(
                                        width: double.infinity,

                                        padding: const EdgeInsets.all(14),

                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,

                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),

                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.menu_book,
                                              color: Colors.blue,
                                            ),

                                            const SizedBox(width: 10),

                                            Expanded(
                                              child: Text(task['matkul']),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 12),

                                      // DOSEN
                                      Container(
                                        width: double.infinity,

                                        padding: const EdgeInsets.all(14),

                                        decoration: BoxDecoration(
                                          color: Colors.green.shade50,

                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),

                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.person,
                                              color: Colors.green,
                                            ),

                                            const SizedBox(width: 10),

                                            Expanded(
                                              child: Text(task['dosen']),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 12),

                                      // DEADLINE
                                      Container(
                                        width: double.infinity,

                                        padding: const EdgeInsets.all(14),

                                        decoration: BoxDecoration(
                                          color: Colors.orange.shade50,

                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),

                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.calendar_today,
                                              color: Colors.orange,
                                            ),

                                            const SizedBox(width: 10),

                                            Expanded(
                                              child: Text(
                                                DateFormat(
                                                  'dd MMMM yyyy',
                                                  'id_ID',
                                                ).format(
                                                  DateFormat(
                                                    'dd MMMM yyyy',
                                                    'en_US',
                                                  ).parse(task['deadline']),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 12),

                                      // DESKRIPSI
                                      Container(
                                        width: double.infinity,

                                        padding: const EdgeInsets.all(14),

                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,

                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),

                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,

                                          children: [
                                            const Text(
                                              'Deskripsi',

                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),

                                            const SizedBox(height: 8),

                                            Text(task['deskripsi'] ?? '-'),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 15),

                                      // STATUS
                                      Row(
                                        children: [
                                          const Text(
                                            'Status : ',

                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),

                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),

                                            decoration: BoxDecoration(
                                              color: task['status'] == 'Selesai'
                                                  ? Colors.green
                                                  : task['status'] == 'Progress'
                                                  ? Colors.orange
                                                  : Colors.red,

                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),

                                            child: Text(
                                              task['status'],

                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 25),

                                      Row(
                                        children: [
                                          //EDIT
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.blue,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                    ),

                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                              ),

                                              onPressed: () {
                                                Navigator.pop(context);

                                                showEditDialog(task); // fitur edit tugas
                                              },

                                              icon: const Icon(
                                                Icons.edit,
                                                color: Colors.white,
                                              ),

                                              label: const Text(
                                                'Edit',

                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 10),

                                          //HAPUS
                                          Expanded(
                                            child: ElevatedButton.icon(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      vertical: 14,
                                                    ),

                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                              ),

                                              onPressed: () {
                                                Navigator.pop(context);

                                                showDeleteDialog(task);
                                              },

                                              icon: const Icon(
                                                Icons.delete,
                                                color: Colors.white,
                                              ),

                                              label: const Text(
                                                'Hapus',

                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },

                        child: Container(
                          padding: const EdgeInsets.all(18),

                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [
                              // ICON
                              Container(
                                padding: const EdgeInsets.all(14),

                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,

                                  borderRadius: BorderRadius.circular(16),
                                ),

                                child: const Icon(
                                  Icons.assignment_outlined,
                                  color: Colors.blue,
                                  size: 28,
                                ),
                              ),

                              const SizedBox(width: 16),

                              // ISI
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,

                                  children: [
                                    // NAMA TUGAS
                                    Text(
                                      task['tugas'],

                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    // MATKUL
                                    Text(
                                      '${task['matkul']} • ${task['dosen']}',

                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                        fontSize: 14,
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    // DEADLINE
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

                              // STATUS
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
          ],
        ),
      ),

      // FLOAT BUTTON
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

  // CATEGORY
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

  // showEditDialog
  void showEditDialog(var task) {
    TextEditingController tugasController = TextEditingController(
      text: task['tugas'],
    );

    TextEditingController matkulController = TextEditingController(
      text: task['matkul'],
    );

    TextEditingController dosenController = TextEditingController(
      text: task['dosen'],
    );

    TextEditingController deadlineController = TextEditingController(
      text: task['deadline'],
    );

    TextEditingController deskripsiController = TextEditingController(
      text: task['deskripsi'],
    );

    String selectedStatus = task['status'];

    showDialog(
      context: context,

      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Edit Tugas'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    TextField(
                      controller: tugasController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Tugas',
                      ),
                    ),

                    TextField(
                      controller: matkulController,
                      decoration: const InputDecoration(
                        labelText: 'Mata Kuliah',
                      ),
                    ),

                    TextField(
                      controller: dosenController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Dosen',
                      ),
                    ),

                    TextField(
                      controller: deadlineController,
                      decoration: const InputDecoration(labelText: 'Deadline'),
                    ),

                    TextField(
                      controller: deskripsiController,
                      decoration: const InputDecoration(labelText: 'Deskripsi'),
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField(
                      value: selectedStatus,
                      items: const [
                        DropdownMenuItem(
                          value: 'Belum Selesai',
                          child: Text('Belum Selesai'),
                        ),

                        DropdownMenuItem(
                          value: 'Progress',
                          child: Text('Progress'),
                        ),

                        DropdownMenuItem(
                          value: 'Selesai',
                          child: Text('Selesai'),
                        ),
                      ],

                      onChanged: (value) {
                        setStateDialog(() {
                          selectedStatus = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),

              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  child: const Text('Batal'),
                ),

                ElevatedButton(
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user!.uid)
                        .collection('tasks')
                        .doc(task.id)
                        .update({
                          'tugas': tugasController.text,
                          'matkul': matkulController.text,
                          'dosen': dosenController.text,
                          'deadline': deadlineController.text,
                          'deskripsi': deskripsiController.text,
                          'status': selectedStatus,
                        });

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tugas berhasil diperbarui'),
                      ),
                    );
                  },

                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  //showDeleteDialog
  void showDeleteDialog(var task) {
    showDialog(
      context: context,

      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Tugas'),

          content: Text('Yakin ingin menghapus "${task['tugas']}"?'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },

              child: const Text('Batal'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),

              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user!.uid)
                    .collection('tasks')
                    .doc(task.id)
                    .delete();

                Navigator.pop(context);
              },

              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
