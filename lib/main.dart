import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(const HospitalQueueApp());
}

// ------------------------------------------
// 1. MODEL
// ------------------------------------------
class Appointment {
  String id;
  String patientName;
  String hnNumber;
  String department;
  String time;
  String status; // waiting_doc (รอ), examining (ตรวจอยู่), waiting_med (รอรับยา), completed (เสร็จ)
  DateTime date;

  Appointment({
    required this.id,
    required this.patientName,
    required this.hnNumber,
    required this.department,
    required this.time,
    this.status = 'waiting_doc',
    required this.date,
  });
}

// ------------------------------------------
// 2. MAIN APP
// ------------------------------------------
class HospitalQueueApp extends StatefulWidget {
  const HospitalQueueApp({super.key});

  @override
  State<HospitalQueueApp> createState() => _HospitalQueueAppState();
}

class _HospitalQueueAppState extends State<HospitalQueueApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Q-Rath Final',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.light),
        scaffoldBackgroundColor: Colors.grey[50],
        appBarTheme: const AppBarTheme(backgroundColor: Colors.teal, foregroundColor: Colors.white),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
        scaffoldBackgroundColor: Colors.grey[900],
        appBarTheme: AppBarTheme(backgroundColor: Colors.grey[800], foregroundColor: Colors.white),
      ),
      themeMode: _themeMode,
      home: SplashScreen(toggleTheme: toggleTheme),
    );
  }
}

// ------------------------------------------
// 3. SPLASH SCREEN
// ------------------------------------------
class SplashScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const SplashScreen({super.key, required this.toggleTheme});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 2));
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();

    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainAppStructure(toggleTheme: widget.toggleTheme)),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.teal, Colors.tealAccent]),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.local_hospital_rounded, size: 80, color: Colors.teal),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Q-Rath Final", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 10),
            const Text("ระบบคิวอัจฉริยะ & ค้นหาประวัติ", style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 50),
            const CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------
// 4. MAIN STRUCTURE (State Center)
// ------------------------------------------
class MainAppStructure extends StatefulWidget {
  final VoidCallback toggleTheme;
  const MainAppStructure({super.key, required this.toggleTheme});

  @override
  State<MainAppStructure> createState() => _MainAppStructureState();
}

class _MainAppStructureState extends State<MainAppStructure> {
  int _currentIndex = 0;

  // Mock Data
  List<Appointment> appointments = [
    Appointment(id: '1', patientName: 'คุณยายสมศรี', hnNumber: '1100234567890', department: 'อายุรกรรม', time: '09:00', status: 'examining', date: DateTime.now()),
    Appointment(id: '2', patientName: 'น้องภูผา', hnNumber: '1100567890123', department: 'กุมารเวช', time: '09:30', status: 'waiting_doc', date: DateTime.now()),
    Appointment(id: '3', patientName: 'ลุงศักดิ์', hnNumber: '5550004448881', department: 'กระดูกและข้อ', time: '10:00', status: 'waiting_doc', date: DateTime.now()),
    Appointment(id: '4', patientName: 'ป้าแจ่ม', hnNumber: '3330004448881', department: 'อายุรกรรม', time: '08:30', status: 'completed', date: DateTime.now()),
  ];

  // ฟังก์ชัน 1: เลื่อนสถานะ (ตรวจเสร็จ -> ไปรับยา -> จบ)
  void _advanceStatus(Appointment appt) {
    setState(() {
      if (appt.status == 'waiting_doc' || appt.status == 'examining') {
        appt.status = 'waiting_med'; 
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("ส่งคุณ ${appt.patientName} ไปห้องยาแล้ว")));
      } else if (appt.status == 'waiting_med') {
        appt.status = 'completed';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("บันทึกประวัติเรียบร้อย")));
      }
    });
  }

  // ฟังก์ชัน 2: เริ่มตรวจ (ใช้กดจากหน้า QR)
  void _startExam(Appointment appt) {
    setState(() {
      appt.status = 'examining';
    });
  }

  void _triggerSOS() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.red[50],
        title: const Row(children: [Icon(Icons.warning, color: Colors.red), SizedBox(width: 10), Text("แจ้งเหตุฉุกเฉิน!", style: TextStyle(color: Colors.red))]),
        content: const Text("ต้องการเรียกรถพยาบาลทันทีหรือไม่?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ยกเลิก")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("ส่งสัญญาณเรียกทีมฉุกเฉินแล้ว!"), backgroundColor: Colors.red)); }, 
            child: const Text("ยืนยัน")
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // แยก List ตามสถานะ
    List<Appointment> doctorQueue = appointments.where((a) => a.status == 'waiting_doc' || a.status == 'examining').toList();
    List<Appointment> pharmacyQueue = appointments.where((a) => a.status == 'waiting_med').toList();
    List<Appointment> historyList = appointments.where((a) => a.status == 'completed').toList();

    final List<Widget> pages = [
      DoctorQueuePage(
        list: doctorQueue, 
        onAdvance: _advanceStatus, 
        onStartExam: _startExam, // ส่งฟังก์ชันเริ่มตรวจไป
        onAdd: (newItem) => setState(() => appointments.add(newItem)), 
        toggleTheme: widget.toggleTheme,
        onSOS: _triggerSOS,
      ),
      PharmacyQueuePage(list: pharmacyQueue, onAdvance: _advanceStatus),
      HistoryPage(list: historyList), // หน้าประวัติ (ที่มี Search)
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'คิวตรวจ'),
          NavigationDestination(icon: Icon(Icons.medication_liquid), label: 'รับยา'),
          NavigationDestination(icon: Icon(Icons.history), label: 'ประวัติ'),
        ],
      ),
    );
  }
}

// ------------------------------------------
// TAB 1: คิวตรวจ (แก้ให้กดเข้า QR แล้วเริ่มตรวจ)
// ------------------------------------------
class DoctorQueuePage extends StatefulWidget {
  final List<Appointment> list;
  final Function(Appointment) onAdvance;
  final Function(Appointment) onStartExam; // รับฟังก์ชันเริ่มตรวจ
  final Function(Appointment) onAdd;
  final VoidCallback toggleTheme;
  final VoidCallback onSOS;

  const DoctorQueuePage({super.key, required this.list, required this.onAdvance, required this.onStartExam, required this.onAdd, required this.toggleTheme, required this.onSOS});

  @override
  State<DoctorQueuePage> createState() => _DoctorQueuePageState();
}

class _DoctorQueuePageState extends State<DoctorQueuePage> {
  String _filter = "ทั้งหมด"; 

  @override
  Widget build(BuildContext context) {
    List<Appointment> displayedList = widget.list;
    if (_filter != "ทั้งหมด") {
      displayedList = widget.list.where((a) => a.department == _filter).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('คิวพบแพทย์'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_active, color: Colors.redAccent), onPressed: widget.onSOS),
          IconButton(icon: const Icon(Icons.brightness_6), onPressed: widget.toggleTheme),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(10),
            child: Row(
              children: ["ทั้งหมด", "อายุรกรรม", "กุมารเวช", "ศัลยกรรม", "กระดูกและข้อ"].map((dept) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(dept),
                    selected: _filter == dept,
                    onSelected: (bool selected) => setState(() => _filter = dept),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: displayedList.isEmpty 
              ? const Center(child: Text("ไม่พบคิวในแผนกนี้"))
              : ListView.builder(
                  itemCount: displayedList.length,
                  itemBuilder: (context, index) => _buildCard(context, displayedList[index]),
                ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text("จองคิว"),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        onPressed: () async {
          final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const BookingForm()));
          if (result != null) widget.onAdd(result);
        },
      ),
    );
  }

  Widget _buildCard(BuildContext context, Appointment appt) {
    bool isExamining = appt.status == 'examining';
    return Dismissible(
      key: ValueKey(appt.id),
      direction: DismissDirection.startToEnd, // ปัดขวาเพื่อส่งไปรับยา
      background: Container(color: Colors.blue, alignment: Alignment.centerLeft, padding: const EdgeInsets.only(left: 20), child: const Row(children: [Icon(Icons.medication, color: Colors.white), SizedBox(width: 10), Text("ส่งไปรับยา", style: TextStyle(color: Colors.white))])),
      onDismissed: (_) => widget.onAdvance(appt),
      child: Card(
        // เปลี่ยนสี: เขียว=ตรวจอยู่, ขาว=รอ
        color: isExamining ? Colors.green.shade100 : null,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: ListTile(
          onTap: () {
            // กดแล้วไปหน้า QR (พร้อมปุ่มกดเริ่มตรวจ)
            Navigator.push(context, MaterialPageRoute(builder: (context) => TicketDetailScreen(
              appointment: appt,
              onStartExam: () => widget.onStartExam(appt), // ส่งคำสั่งเริ่มตรวจเข้าไป
            )));
          },
          leading: CircleAvatar(
            backgroundColor: isExamining ? Colors.green : Colors.grey,
            child: Icon(Icons.person, color: Colors.white),
          ),
          title: Text(appt.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("เวลา: ${appt.time} น. | แผนก: ${appt.department}"),
              if (isExamining)
                const Text("● กำลังตรวจ (กดปัดขวาเมื่อเสร็จ)", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
              else
                const Text("○ รอเรียก (แตะเพื่อเริ่มตรวจ)", style: TextStyle(color: Colors.grey))
            ],
          ),
          trailing: const Icon(Icons.qr_code),
        ),
      ),
    );
  }
}

// ------------------------------------------
// PAGE: หน้าบัตรคิว QR Code (เพิ่มปุ่มยืนยัน)
// ------------------------------------------
class TicketDetailScreen extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback onStartExam; // ฟังก์ชันกดเริ่ม

  const TicketDetailScreen({super.key, required this.appointment, required this.onStartExam});

  @override
  Widget build(BuildContext context) {
    bool isWaiting = appointment.status == 'waiting_doc';

    return Scaffold(
      appBar: AppBar(title: const Text("บัตรคิวอิเล็กทรอนิกส์")),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Card(
                  elevation: 10,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      children: [
                        Text(appointment.department, style: const TextStyle(fontSize: 18, color: Colors.grey)),
                        const SizedBox(height: 10),
                        Text(appointment.time, style: const TextStyle(fontSize: 60, fontWeight: FontWeight.bold, color: Colors.teal)),
                        const Text("เวลานัดหมาย", style: TextStyle(color: Colors.grey)),
                        const Divider(height: 40, thickness: 2),
                        Text(appointment.patientName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        Text("HN: ${appointment.hnNumber}"),
                        const SizedBox(height: 20),
                        Container(
                          width: 150, height: 150,
                          color: Colors.black,
                          alignment: Alignment.center,
                          child: const Icon(Icons.qr_code_2, color: Colors.white, size: 120),
                        ),
                        const SizedBox(height: 10),
                        Text(isWaiting ? "สแกนเพื่อเริ่มการตรวจ" : "กำลังดำเนินการตรวจ", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                
                // *** ปุ่มใหม่: ยืนยันเข้าห้องตรวจ ***
                if (isWaiting) 
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(15),
                      ),
                      onPressed: () {
                        onStartExam(); // สั่งเปลี่ยนสถานะ
                        Navigator.pop(context); // ปิดหน้านี้กลับไปหน้าหลัก
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("เริ่มการตรวจแล้ว!")));
                      },
                      icon: const Icon(Icons.check_circle),
                      label: const Text("ยืนยันเข้าห้องตรวจ (Start Exam)", style: TextStyle(fontSize: 18)),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(10)),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.monitor_heart, color: Colors.green),
                        SizedBox(width: 10),
                        Text("ผู้ป่วยกำลังตรวจ", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
          
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("กลับไปหน้าหลัก"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------
// TAB 3: ประวัติการรักษา (เพิ่ม SEARCH BAR)
// ------------------------------------------
class HistoryPage extends StatefulWidget {
  final List<Appointment> list;
  const HistoryPage({super.key, required this.list});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _searchQuery = ""; // ตัวแปรเก็บคำค้นหา

  @override
  Widget build(BuildContext context) {
    // กรองรายชื่อตามคำค้นหา
    final filteredList = widget.list.where((appt) {
      return appt.patientName.contains(_searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('ประวัติการรักษา'), backgroundColor: Colors.blueGrey),
      body: Column(
        children: [
          // ช่องค้นหา (Search Bar)
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'ค้นหาชื่อคนไข้ในประวัติ...',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value; // อัปเดตคำค้นหา
                });
              },
            ),
          ),
          
          // List ที่กรองแล้ว
          Expanded(
            child: filteredList.isEmpty
              ? const Center(child: Text("ไม่พบประวัติที่ค้นหา"))
              : ListView.builder(
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final appt = filteredList[index];
                    return ListTile(
                      leading: const Icon(Icons.history, color: Colors.blueGrey),
                      title: Text(appt.patientName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${appt.department} | ${appt.date.day}/${appt.date.month}"),
                      trailing: const Icon(Icons.check_circle, color: Colors.green),
                    );
                  },
                ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------
// TAB 2 & FORM (คงเดิม)
// ------------------------------------------
class PharmacyQueuePage extends StatelessWidget {
  final List<Appointment> list;
  final Function(Appointment) onAdvance;
  const PharmacyQueuePage({super.key, required this.list, required this.onAdvance});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('คิวรับยา'), backgroundColor: Colors.purple, foregroundColor: Colors.white),
      body: list.isEmpty 
        ? const Center(child: Text("ไม่มีคิวรอรับยา"))
        : ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, index) {
              final appt = list[index];
              return Dismissible(
                key: ValueKey(appt.id),
                direction: DismissDirection.endToStart,
                background: Container(color: Colors.green, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Text("รับยาแล้ว", style: TextStyle(color: Colors.white))),
                onDismissed: (_) => onAdvance(appt),
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_pharmacy, color: Colors.purple),
                    title: Text(appt.patientName),
                    subtitle: const Text("รอจ่ายยา (ปัดซ้ายเพื่อจบงาน)"),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
              );
            },
          ),
    );
  }
}

class BookingForm extends StatefulWidget {
  const BookingForm({super.key});
  @override
  State<BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<BookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _hnCtrl = TextEditingController();
  String? _selectedDept;
  TimeOfDay? _selectedTime;

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) setState(() => _selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("จองคิวใหม่")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: "ชื่อ-นามสกุล", border: OutlineInputBorder()), validator: (v) => v!.isEmpty ? "ระบุชื่อ" : null),
              const SizedBox(height: 15),
              TextFormField(controller: _hnCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "เลขบัตร", border: OutlineInputBorder()), validator: (v) => v!.length != 13 ? "ครบ 13 หลัก" : null),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _selectedDept,
                decoration: const InputDecoration(labelText: "แผนก", border: OutlineInputBorder()),
                items: ["อายุรกรรม", "ศัลยกรรม", "กระดูกและข้อ", "กุมารเวช"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => setState(() => _selectedDept = val),
              ),
              const SizedBox(height: 15),
              ListTile(
                title: Text(_selectedTime == null ? "เลือกเวลาจอง" : "เวลา: ${_selectedTime!.format(context)}"),
                trailing: const Icon(Icons.access_time),
                tileColor: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Colors.grey)),
                onTap: _pickTime,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, padding: const EdgeInsets.all(15)),
                onPressed: () {
                  if (_selectedTime == null) return;
                  if (_formKey.currentState!.validate()) {
                    Navigator.pop(context, Appointment(
                      id: DateTime.now().toString(),
                      patientName: _nameCtrl.text,
                      hnNumber: _hnCtrl.text,
                      department: _selectedDept!,
                      time: _selectedTime!.format(context),
                      date: DateTime.now(),
                    ));
                  }
                },
                child: const Text("ยืนยัน"),
              )
            ],
          ),
        ),
      ),
    );
  }
}