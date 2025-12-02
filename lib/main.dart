import 'package:flutter/material.dart';

void main() {
  runApp(const HallManagementApp());
}

/// Root widget
class HallManagementApp extends StatelessWidget {
  const HallManagementApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appState = AppState()..seedDemoData();

    return AppStateScope(
      notifier: appState,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Hall Management System',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          useMaterial3: true,
        ),
        home: const MainShell(),
      ),
    );
  }
}

/// Simple models
class Student {
  final int id;
  String name;
  String regNo;
  String department;
  String phone;
  int? roomId;

  Student({
    required this.id,
    required this.name,
    required this.regNo,
    required this.department,
    required this.phone,
    this.roomId,
  });
}

class Room {
  final int id;
  String number;
  int capacity;
  String type;
  int floor;

  Room({
    required this.id,
    required this.number,
    required this.capacity,
    required this.type,
    required this.floor,
  });
}

/// Global app state
class AppState extends ChangeNotifier {
  int _studentIdCounter = 1;
  int _roomIdCounter = 1;

  final List<Student> _students = [];
  final List<Room> _rooms = [];

  List<Student> get students => List.unmodifiable(_students);
  List<Room> get rooms => List.unmodifiable(_rooms);

  int get totalStudents => _students.length;
  int get totalRooms => _rooms.length;

  /// Occupied beds = number of students with roomId != null
  int get occupiedBeds => _students.where((s) => s.roomId != null).length;

  /// Total beds = sum of room capacities
  int get totalBeds =>
      _rooms.fold<int>(0, (sum, r) => sum + (r.capacity <= 0 ? 0 : r.capacity));

  double get occupancyRate {
    if (totalBeds == 0) return 0;
    return occupiedBeds / totalBeds;
  }

  /// For each room, how many students are assigned
  int countStudentsInRoom(int roomId) {
    return _students.where((s) => s.roomId == roomId).length;
  }

  Room? findRoomById(int id) {
    try {
      return _rooms.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  Student? findStudentById(int id) {
    try {
      return _students.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Seed some demo data
  void seedDemoData() {
    if (_rooms.isNotEmpty || _students.isNotEmpty) return;

    addRoom(
      number: '101',
      capacity: 4,
      type: 'General',
      floor: 1,
    );
    addRoom(
      number: '102',
      capacity: 3,
      type: 'General',
      floor: 1,
    );
    addRoom(
      number: '201',
      capacity: 2,
      type: 'Single',
      floor: 2,
    );

    final s1 = addStudent(
      name: 'Rahim',
      regNo: 'CSE-1901',
      department: 'CSE',
      phone: '017xxxxxxxx',
    );
    final s2 = addStudent(
      name: 'Karim',
      regNo: 'EEE-1905',
      department: 'EEE',
      phone: '018xxxxxxxx',
    );
    final s3 = addStudent(
      name: 'Rafi',
      regNo: 'BBA-2003',
      department: 'BBA',
      phone: '016xxxxxxxx',
    );

    assignStudentToRoom(s1.id, _rooms[0].id);
    assignStudentToRoom(s2.id, _rooms[0].id);
    assignStudentToRoom(s3.id, _rooms[1].id);
  }

  /// CRUD: Student
  Student addStudent({
    required String name,
    required String regNo,
    required String department,
    required String phone,
  }) {
    final student = Student(
      id: _studentIdCounter++,
      name: name,
      regNo: regNo,
      department: department,
      phone: phone,
    );
    _students.add(student);
    notifyListeners();
    return student;
  }

  void updateStudent(Student updated) {
    final index = _students.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      _students[index] = updated;
      notifyListeners();
    }
  }

  void deleteStudent(int id) {
    _students.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  /// CRUD: Room
  Room addRoom({
    required String number,
    required int capacity,
    required String type,
    required int floor,
  }) {
    final room = Room(
      id: _roomIdCounter++,
      number: number,
      capacity: capacity,
      type: type,
      floor: floor,
    );
    _rooms.add(room);
    notifyListeners();
    return room;
  }

  void updateRoom(Room updated) {
    final index = _rooms.indexWhere((r) => r.id == updated.id);
    if (index != -1) {
      _rooms[index] = updated;
      notifyListeners();
    }
  }

  void deleteRoom(int id) {
    // Unassign students from this room
    for (final s in _students) {
      if (s.roomId == id) {
        s.roomId = null;
      }
    }
    _rooms.removeWhere((r) => r.id == id);
    notifyListeners();
  }

  /// Assign/Unassign student to room.
  /// Returns true if success, false if capacity exceeded.
  bool assignStudentToRoom(int studentId, int? roomId) {
    final student = findStudentById(studentId);
    if (student == null) return false;

    if (roomId == null) {
      // unassign
      student.roomId = null;
      notifyListeners();
      return true;
    }

    final room = findRoomById(roomId);
    if (room == null) return false;

    final currentCount = countStudentsInRoom(roomId);
    if (currentCount >= room.capacity) {
      return false;
    }
    student.roomId = roomId;
    notifyListeners();
    return true;
  }
}

/// Inherited scope for AppState
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    Key? key,
    required AppState notifier,
    required Widget child,
  }) : super(key: key, notifier: notifier, child: child);

  static AppState of(BuildContext context) {
    final scope =
    context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in context');
    return scope!.notifier!;
  }
}

/// Main shell with bottom navigation
class MainShell extends StatefulWidget {
  const MainShell({Key? key}) : super(key: key);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final _pages = const [
    DashboardScreen(),
    StudentsScreen(),
    RoomsScreen(),
  ];

  final _titles = const [
    'Dashboard',
    'Students',
    'Rooms',
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return AnimatedBuilder(
      animation: appState,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_currentIndex]),
          ),
          body: _pages[_currentIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.people),
                label: 'Students',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.home_work),
                label: 'Rooms',
              ),
            ],
          ),
        );
      },
    );
  }
}

/// DASHBOARD
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  Widget _buildStatCard({
    required String title,
    required String value,
    IconData? icon,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: icon != null ? Icon(icon) : null,
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    final occupRate = (appState.occupancyRate * 100).toStringAsFixed(1);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          _buildStatCard(
            title: 'Total Students',
            value: appState.totalStudents.toString(),
            icon: Icons.people,
          ),
          _buildStatCard(
            title: 'Total Rooms',
            value: appState.totalRooms.toString(),
            icon: Icons.home_work,
          ),
          _buildStatCard(
            title: 'Total Beds',
            value: appState.totalBeds.toString(),
            icon: Icons.bed,
          ),
          _buildStatCard(
            title: 'Occupied Beds',
            value: appState.occupiedBeds.toString(),
            icon: Icons.event_seat,
          ),
          const SizedBox(height: 16),
          const Text(
            'Occupancy Rate',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: appState.occupancyRate.clamp(0.0, 1.0),
              minHeight: 18,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text('$occupRate%'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Rooms Overview',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...appState.rooms.map(
                (room) {
              final count = appState.countStudentsInRoom(room.id);
              final value = room.capacity == 0
                  ? 0.0
                  : (count / room.capacity).clamp(0.0, 1.0);
              return Card(
                child: ListTile(
                  title: Text('Room ${room.number} (${room.type})'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Floor ${room.floor}'),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: value,
                      ),
                      const SizedBox(height: 4),
                      Text('Occupancy: $count / ${room.capacity}'),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// STUDENTS
class StudentsScreen extends StatelessWidget {
  const StudentsScreen({Key? key}) : super(key: key);

  void _openStudentForm(BuildContext context, {Student? student}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          top: 16,
        ),
        child: StudentForm(student: student),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openStudentForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: appState.students.length,
        itemBuilder: (context, index) {
          final student = appState.students[index];
          final room =
          student.roomId != null ? appState.findRoomById(student.roomId!) : null;

          return Card(
            child: ListTile(
              title: Text(student.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Reg: ${student.regNo}'),
                  Text('Dept: ${student.department}'),
                  Text('Phone: ${student.phone}'),
                  Text('Room: ${room?.number ?? 'Not assigned'}'),
                ],
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _openStudentForm(context, student: student);
                  } else if (value == 'delete') {
                    _confirmDelete(context, student);
                  } else if (value == 'assign') {
                    _showAssignRoomDialog(context, student);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'assign',
                    child: Text('Assign / Change Room'),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Student student) {
    final appState = AppStateScope.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Student'),
        content: Text('Are you sure you want to delete ${student.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.deleteStudent(student.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAssignRoomDialog(BuildContext context, Student student) {
    final appState = AppStateScope.of(context);
    int? selectedRoomId = student.roomId;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Assign Room'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<int?>(
                title: const Text('No Room (Unassign)'),
                value: null,
                groupValue: selectedRoomId,
                onChanged: (value) {
                  selectedRoomId = value;
                  // Force rebuild
                  (context as Element).markNeedsBuild();
                },
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: appState.rooms.length,
                  itemBuilder: (context, index) {
                    final room = appState.rooms[index];
                    final count = appState.countStudentsInRoom(room.id);
                    final isFull = count >= room.capacity;

                    return RadioListTile<int?>(
                      title: Text('Room ${room.number} (${room.type})'),
                      subtitle: Text(
                          'Floor ${room.floor} • $count / ${room.capacity}'),
                      value: room.id,
                      groupValue: selectedRoomId,
                      onChanged: isFull
                          ? null
                          : (value) {
                        selectedRoomId = value;
                        (context as Element).markNeedsBuild();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final ok = appState.assignStudentToRoom(
                  student.id, selectedRoomId);
              Navigator.pop(context);
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Room is already full!'),
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

/// Student add/edit form
class StudentForm extends StatefulWidget {
  final Student? student;

  const StudentForm({Key? key, this.student}) : super(key: key);

  @override
  State<StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<StudentForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _regCtrl;
  late TextEditingController _deptCtrl;
  late TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl =
        TextEditingController(text: widget.student?.name ?? '');
    _regCtrl =
        TextEditingController(text: widget.student?.regNo ?? '');
    _deptCtrl =
        TextEditingController(text: widget.student?.department ?? '');
    _phoneCtrl =
        TextEditingController(text: widget.student?.phone ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _regCtrl.dispose();
    _deptCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final appState = AppStateScope.of(context);

    if (widget.student == null) {
      appState.addStudent(
        name: _nameCtrl.text.trim(),
        regNo: _regCtrl.text.trim(),
        department: _deptCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
      );
    } else {
      final updated = Student(
        id: widget.student!.id,
        name: _nameCtrl.text.trim(),
        regNo: _regCtrl.text.trim(),
        department: _deptCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        roomId: widget.student!.roomId,
      );
      appState.updateStudent(updated);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.student != null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEdit ? 'Edit Student' : 'Add Student',
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Name'),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _regCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Registration No'),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _deptCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Department'),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _phoneCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Phone'),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: Text(isEdit ? 'Save Changes' : 'Add'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ROOMS
class RoomsScreen extends StatelessWidget {
  const RoomsScreen({Key? key}) : super(key: key);

  void _openRoomForm(BuildContext context, {Room? room}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          top: 16,
        ),
        child: RoomForm(room: room),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openRoomForm(context),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: appState.rooms.length,
        itemBuilder: (context, index) {
          final room = appState.rooms[index];
          final count = appState.countStudentsInRoom(room.id);
          final isFull = count >= room.capacity;

          return Card(
            child: ListTile(
              title: Text('Room ${room.number} (${room.type})'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Floor: ${room.floor}'),
                  Text('Capacity: ${room.capacity}'),
                  Text('Occupied: $count'),
                  const SizedBox(height: 4),
                  if (isFull)
                    const Text(
                      'Room is full',
                      style: TextStyle(color: Colors.red),
                    ),
                ],
              ),
              onTap: () => _openRoomDetails(context, room),
              trailing: PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _openRoomForm(context, room: room);
                  } else if (value == 'delete') {
                    _confirmDelete(context, room);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Room room) {
    final appState = AppStateScope.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Room'),
        content:
        Text('Are you sure you want to delete Room ${room.number}? '
            'All assigned students will be unassigned.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              appState.deleteRoom(room.id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _openRoomDetails(BuildContext context, Room room) {
    final appState = AppStateScope.of(context);

    final studentsInRoom = appState.students
        .where((s) => s.roomId == room.id)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Room ${room.number} Details',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text('Type: ${room.type}'),
              Text('Floor: ${room.floor}'),
              Text('Capacity: ${room.capacity}'),
              Text('Occupied: ${studentsInRoom.length}'),
              const Divider(height: 24),
              const Text(
                'Assigned Students',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: studentsInRoom.isEmpty
                    ? const Center(
                  child: Text('No students assigned to this room.'),
                )
                    : ListView.builder(
                  itemCount: studentsInRoom.length,
                  itemBuilder: (context, index) {
                    final s = studentsInRoom[index];
                    return ListTile(
                      title: Text(s.name),
                      subtitle: Text(s.regNo),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          appState.assignStudentToRoom(s.id, null);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Room add/edit form
class RoomForm extends StatefulWidget {
  final Room? room;

  const RoomForm({Key? key, this.room}) : super(key: key);

  @override
  State<RoomForm> createState() => _RoomFormState();
}

class _RoomFormState extends State<RoomForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numberCtrl;
  late TextEditingController _capacityCtrl;
  late TextEditingController _typeCtrl;
  late TextEditingController _floorCtrl;

  @override
  void initState() {
    super.initState();
    _numberCtrl =
        TextEditingController(text: widget.room?.number ?? '');
    _capacityCtrl = TextEditingController(
        text: widget.room?.capacity.toString() ?? '');
    _typeCtrl =
        TextEditingController(text: widget.room?.type ?? '');
    _floorCtrl = TextEditingController(
        text: widget.room?.floor.toString() ?? '');
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    _capacityCtrl.dispose();
    _typeCtrl.dispose();
    _floorCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final appState = AppStateScope.of(context);
    final capacity = int.tryParse(_capacityCtrl.text) ?? 0;
    final floor = int.tryParse(_floorCtrl.text) ?? 0;

    if (widget.room == null) {
      appState.addRoom(
        number: _numberCtrl.text.trim(),
        capacity: capacity,
        type: _typeCtrl.text.trim(),
        floor: floor,
      );
    } else {
      final updated = Room(
        id: widget.room!.id,
        number: _numberCtrl.text.trim(),
        capacity: capacity,
        type: _typeCtrl.text.trim(),
        floor: floor,
      );
      appState.updateRoom(updated);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.room != null;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEdit ? 'Edit Room' : 'Add Room',
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _numberCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Room Number'),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _capacityCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Capacity'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Required';
                    }
                    final c = int.tryParse(v);
                    if (c == null || c <= 0) {
                      return 'Enter valid capacity';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _typeCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Type (e.g. General, Single)'),
                  validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _floorCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Floor'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Required';
                    }
                    final f = int.tryParse(v);
                    if (f == null) {
                      return 'Enter valid floor';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: _save,
                    child: Text(isEdit ? 'Save Changes' : 'Add'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
