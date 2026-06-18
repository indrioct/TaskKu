import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'custom_drawer.dart';
import 'package:intl/intl.dart';

class KalenderPage extends StatefulWidget {
  const KalenderPage({super.key});

  @override
  State<KalenderPage> createState() => _KalenderPageState();
}

class _KalenderPageState extends State<KalenderPage> {
  DateTime _focusedDay = DateTime.now(); // bulan yg sedang ditampilkan dikalender
  DateTime? _selectedDay = DateTime.now(); // tanggal yg dipilih user

  String username = '';
  String email = '';

  @override
  void initState() {
    super.initState();
    loadUsername();
  }

  void loadUsername() async {
    User? user = FirebaseAuth.instance.currentUser;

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

  User? user = FirebaseAuth.instance.currentUser;

  DateTime parseDeadline(String deadline) { // mengubah deadline dari String menjadi DateTime 
    return DateFormat('dd MMMM yyyy', 'en_US').parse(deadline);
  }

  bool isSameDate(DateTime a, DateTime b) { // check apakah ada tanggal yg sama
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<QueryDocumentSnapshot> getTasksForSelectedDay( // mengambil tugas dr tanggal yg dipilih
    List<QueryDocumentSnapshot> tasks,
  ) {
    if (_selectedDay == null) return [];

    return tasks.where((task) {
      DateTime deadline = parseDeadline(task['deadline']);

      return isSameDate(deadline, _selectedDay!);
    }).toList();
  }

  int getStatusPriority(String status) { // menentukan prioritas tugas berdasarkan status
    switch (status) {
      case 'Belum Selesai':
        return 1;

      case 'Progress':
        return 2;

      case 'Selesai':
        return 3;

      default:
        return 4;
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Belum Selesai':
        return Colors.red;

      case 'Progress':
        return Colors.orange;

      case 'Selesai':
        return Colors.green;

      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FF),

      //APP BAR
      appBar: AppBar(
        title: const Text('Kalender'),
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      
      drawer: const CustomDrawer(),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .collection('tasks')
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var tasks = snapshot.data!.docs;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Halo, $username 👋',

                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),

                          const SizedBox(height: 4),

                          const Text(
                            'Yuk cek deadline tugasmu',
                            style: TextStyle(fontSize: 16, color: Colors.black54),
                          ),

                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Container(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),

                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _focusedDay = DateTime(
                                    _focusedDay.year,
                                    _focusedDay.month - 1,
                                  );
                                });
                              },
                              icon: const Icon(
                                Icons.chevron_left, // tombol pindah ke bulan sblmnya
                                color: Colors.white,
                              ),
                            ),

                            Text(
                              DateFormat(
                                'MMMM yyyy',
                                'id_ID',
                              ).format(_focusedDay),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _focusedDay = DateTime(
                                    _focusedDay.year,
                                    _focusedDay.month + 1,
                                  );
                                });
                              },
                              icon: const Icon(
                                Icons.chevron_right, // pindah ke bulan berikutnya
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      TableCalendar(
                        locale: 'id_ID',

                        headerVisible: false,

                        firstDay: DateTime.utc(2020, 1, 1),

                        lastDay: DateTime.utc(2035, 12, 31),

                        focusedDay: _focusedDay,

                        selectedDayPredicate: (day) { // menandai tanggal yg sedang dipilih
                          return isSameDay(_selectedDay, day);
                        },

                        onDaySelected: (selectedDay, focusedDay) {
                          setState(() {
                            _selectedDay = selectedDay;

                            _focusedDay = focusedDay;
                          });
                        },

                        eventLoader: (day) { // mengambil tugas yang sesuai dengan tanggal kalender
                          return tasks.where((task) {
                            DateTime deadline = parseDeadline(task['deadline']);

                            return isSameDate(deadline, day);
                          }).toList();
                        },

                        calendarStyle: CalendarStyle(
                          markerSize: 0,

                          selectedDecoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),

                          todayDecoration: BoxDecoration(
                            color: Colors.blue.shade200,
                            shape: BoxShape.circle,
                          ),
                        ),

                        calendarBuilders: CalendarBuilders( // indikator warna status pd kalender
                          markerBuilder: (context, day, events) {
                            if (events.isEmpty) {
                              return null;
                            }

                            bool hasBelum = false;

                            bool hasProgress = false;

                            bool hasSelesai = false;

                            for (var event in events) {
                              final task = event as QueryDocumentSnapshot;

                              switch (task['status']) {
                                case 'Belum Selesai':
                                  hasBelum = true;
                                  break;

                                case 'Progress':
                                  hasProgress = true;
                                  break;

                                case 'Selesai':
                                  hasSelesai = true;
                                  break;
                              }
                            }

                            List<Widget> indicators = [];

                            if (hasBelum) {
                              indicators.add(
                                Container(
                                  width: 30,
                                  height: 4,

                                  decoration: BoxDecoration(
                                    color: Colors.red,

                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            }

                            if (hasProgress) {
                              indicators.add(
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),

                                  child: Container(
                                    width: 30,
                                    height: 4,

                                    decoration: BoxDecoration(
                                      color: Colors.amber,

                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              );
                            }

                            if (hasSelesai) {
                              indicators.add(
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),

                                  child: Container(
                                    width: 30,
                                    height: 4,

                                    decoration: BoxDecoration(
                                      color: Colors.green,

                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              );
                            }

                            return Positioned(
                              bottom: 3,

                              child: Column(
                                mainAxisSize: MainAxisSize.min,

                                children: indicators,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    const Text(
                      'Daftar Tugas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      DateFormat('dd MMM yyyy', 'id_ID').format(_selectedDay!),

                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Builder(
                  builder: (context) {
                    List<QueryDocumentSnapshot> selectedTasks =
                        getTasksForSelectedDay(tasks);

                    selectedTasks.sort( // sort tugas yg belum selesai muncul paling atas
                      (a, b) => getStatusPriority(
                        a['status'],
                      ).compareTo(getStatusPriority(b['status'])),
                    );

                    if (selectedTasks.isEmpty) {
                      return Container(
                        width: double.infinity,

                        padding: const EdgeInsets.all(20),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),

                        child: Column(
                          children: const [
                            Icon(
                              Icons.event_available,
                              size: 50,
                              color: Colors.blue,
                            ),

                            SizedBox(height: 10),

                            Text(
                              'Tidak ada tugas pada tanggal ini',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: selectedTasks.map((task) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),

                          padding: const EdgeInsets.all(16),

                          decoration: BoxDecoration(
                            color: Colors.white,

                            borderRadius: BorderRadius.circular(16),
                          ),

                          child: Column(
                            children: [
                              Container(
                                height: 5,

                                width: double.infinity,

                                decoration: BoxDecoration(
                                  color: getStatusColor(task['status']),

                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),

                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),

                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,

                                      borderRadius: BorderRadius.circular(10),
                                    ),

                                    child: const Icon(
                                      Icons.assignment_outlined,
                                      color: Colors.blue,
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Text(
                                          task['tugas'],

                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          '${task['matkul']} • ${task['dosen']}',

                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),

                                    decoration: BoxDecoration(
                                      color: getStatusColor(task['status']),

                                      borderRadius: BorderRadius.circular(20),
                                    ),

                                    child: Text(
                                      task['status'],

                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
