import 'package:flutter/material.dart';

void main() => runApp(const CampusComplaintApp());

class CampusComplaintApp extends StatelessWidget {
  const CampusComplaintApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Complaints',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3157D5)),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none),
        ),
      ),
      home: const WelcomePage(),
    );
  }
}

class Student {
  final String name, roll, email, password;
  Student(this.name, this.roll, this.email, this.password);
}

class CampusComplaint {
  final int id;
  final String studentName, roll, title, category, description, location;
  String status;
  final DateTime createdAt;
  CampusComplaint({required this.id, required this.studentName, required this.roll,
    required this.title, required this.category, required this.description,
    required this.location, this.status = 'Pending', DateTime? createdAt})
      : createdAt = createdAt ?? DateTime.now();
}

class AppData {
  static final List<Student> students = [];
  static final List<CampusComplaint> complaints = [];
  static int nextId = 1001;
  static const adminEmail = 'admin@campus.com';
  static const adminPassword = 'admin123';
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        Container(width: 100, height: 100,
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(28)),
          child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 54)),
        const SizedBox(height: 24),
        const Text('Campus Complaints', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('A simple way to report and track campus issues.',
          textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 36),
        _bigButton(context, 'Student Login / Register', Icons.school, () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage(isAdmin: false)))),
        const SizedBox(height: 14),
        _bigButton(context, 'Administrator Login', Icons.admin_panel_settings, () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage(isAdmin: true)))),
        const SizedBox(height: 28),
        const Text('Demo admin: admin@campus.com  |  Password: admin123',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
    ))),
  );
  Widget _bigButton(BuildContext c, String text, IconData icon, VoidCallback action) =>
    SizedBox(width: double.infinity, height: 54, child: FilledButton.icon(
      onPressed: action, icon: Icon(icon), label: Text(text)));
}

class LoginPage extends StatefulWidget {
  final bool isAdmin;
  const LoginPage({super.key, required this.isAdmin});
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController(), password = TextEditingController();
  bool register = false;
  final name = TextEditingController(), roll = TextEditingController();
  String? error;
  @override
  void dispose() { email.dispose(); password.dispose(); name.dispose(); roll.dispose(); super.dispose(); }

  void submit() {
    setState(() => error = null);
    final e = email.text.trim().toLowerCase(), p = password.text;
    if (e.isEmpty || p.isEmpty || (register && (name.text.trim().isEmpty || roll.text.trim().isEmpty))) {
      setState(() => error = 'Please fill in all required fields.'); return;
    }
    if (widget.isAdmin) {
      if (e == AppData.adminEmail && p == AppData.adminPassword) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminPage()));
      } else { setState(() => error = 'Invalid administrator credentials.'); }
      return;
    }
    if (register) {
      if (AppData.students.any((s) => s.email == e || s.roll == roll.text.trim())) {
        setState(() => error = 'Email or roll number is already registered.'); return;
      }
      final student = Student(name.text.trim(), roll.text.trim(), e, p);
      AppData.students.add(student);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => StudentPage(student: student)));
    } else {
      final matches = AppData.students.where((s) => s.email == e && s.password == p);
      if (matches.isEmpty) { setState(() => error = 'Account not found. Register first or check your details.'); }
      else { Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => StudentPage(student: matches.first))); }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.isAdmin ? 'Administrator Login' : 'Student Access')),
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.isAdmin ? 'Welcome, Admin' : (register ? 'Create student account' : 'Welcome back'),
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 22),
        if (register && !widget.isAdmin) ...[
          TextField(controller: name, decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person))),
          const SizedBox(height: 12),
          TextField(controller: roll, decoration: const InputDecoration(labelText: 'Roll number', prefixIcon: Icon(Icons.badge))),
          const SizedBox(height: 12),
        ],
        TextField(controller: email, keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email))),
        const SizedBox(height: 12),
        TextField(controller: password, obscureText: true,
          decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock))),
        if (error != null) Padding(padding: const EdgeInsets.only(top: 12),
          child: Text(error!, style: const TextStyle(color: Colors.red))),
        const SizedBox(height: 20),
        FilledButton(onPressed: submit, child: Text(widget.isAdmin ? 'Login' : (register ? 'Create Account' : 'Login'))),
        if (!widget.isAdmin) TextButton(onPressed: () => setState(() { register = !register; error = null; }),
          child: Text(register ? 'Already registered? Login' : 'New student? Create an account')),
      ]),
    )),
  );
}

class StudentPage extends StatefulWidget {
  final Student student;
  const StudentPage({super.key, required this.student});
  @override
  State<StudentPage> createState() => _StudentPageState();
}
class _StudentPageState extends State<StudentPage> {
  List<CampusComplaint> get mine => AppData.complaints.where((c) => c.roll == widget.student.roll).toList().reversed.toList();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Student Dashboard'), actions: [
      IconButton(tooltip: 'Logout', onPressed: () => Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const WelcomePage()), (_) => false), icon: const Icon(Icons.logout))
    ]),
    floatingActionButton: FloatingActionButton.extended(onPressed: () async {
      final created = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => ComplaintForm(student: widget.student)));
      if (created == true) setState(() {});
    }, icon: const Icon(Icons.add), label: const Text('New Complaint')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Text('Hello, ${widget.student.name} 👋', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5), Text('Roll No: ${widget.student.roll}', style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 20),
      Row(children: [
        _stat('Total', mine.length, Colors.blue),
        const SizedBox(width: 10), _stat('Pending', mine.where((c) => c.status == 'Pending').length, Colors.orange),
        const SizedBox(width: 10), _stat('Resolved', mine.where((c) => c.status == 'Resolved').length, Colors.green),
      ]),
      const SizedBox(height: 24),
      const Text('My Complaints', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      if (mine.isEmpty) const _EmptyState(text: 'No complaints submitted yet. Tap “New Complaint” to report an issue.'),
      ...mine.map((c) => ComplaintCard(complaint: c)),
      const SizedBox(height: 70),
    ]),
  );
  Widget _stat(String label, int value, Color color) => Expanded(child: Container(padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: [Text('$value', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: color)),
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54))])));
}

class ComplaintForm extends StatefulWidget {
  final Student student;
  const ComplaintForm({super.key, required this.student});
  @override
  State<ComplaintForm> createState() => _ComplaintFormState();
}
class _ComplaintFormState extends State<ComplaintForm> {
  final title = TextEditingController(), description = TextEditingController(), location = TextEditingController();
  final categories = ['Classroom', 'Hostel', 'Laboratory', 'Library', 'Canteen', 'Transport', 'Internet', 'Other'];
  String category = 'Classroom';
  String? error;
  @override
  void dispose() { title.dispose(); description.dispose(); location.dispose(); super.dispose(); }
  void save() {
    if (title.text.trim().isEmpty || description.text.trim().isEmpty || location.text.trim().isEmpty) {
      setState(() => error = 'Please complete all fields.'); return;
    }
    AppData.complaints.add(CampusComplaint(id: AppData.nextId++, studentName: widget.student.name,
      roll: widget.student.roll, title: title.text.trim(), category: category,
      description: description.text.trim(), location: location.text.trim()));
    Navigator.pop(context, true);
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Submit Complaint')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('Tell us what needs attention', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      TextField(controller: title, decoration: const InputDecoration(labelText: 'Complaint title')),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: category, decoration: const InputDecoration(labelText: 'Category'),
        items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (v) => setState(() => category = v ?? category)),
      const SizedBox(height: 12),
      TextField(controller: location, decoration: const InputDecoration(labelText: 'Location / Block / Room')),
      const SizedBox(height: 12),
      TextField(controller: description, maxLines: 5, decoration: const InputDecoration(labelText: 'Description')),
      if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.red))),
      const SizedBox(height: 18),
      FilledButton.icon(onPressed: save, icon: const Icon(Icons.send), label: const Text('Submit Complaint')),
    ]));
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminPageState();
}
class _AdminPageState extends State<AdminPage> {
  @override
  Widget build(BuildContext context) {
    final all = AppData.complaints.reversed.toList();
    return Scaffold(appBar: AppBar(title: const Text('Admin Dashboard'), actions: [
      IconButton(onPressed: () => Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const WelcomePage()), (_) => false), icon: const Icon(Icons.logout))
    ]),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Complaint Overview', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      const SizedBox(height: 16),
      Row(children: [
        _adminStat('All', all.length, Colors.blue),
        const SizedBox(width: 9), _adminStat('Pending', all.where((c) => c.status == 'Pending').length, Colors.orange),
        const SizedBox(width: 9), _adminStat('In Progress', all.where((c) => c.status == 'In Progress').length, Colors.purple),
        const SizedBox(width: 9), _adminStat('Resolved', all.where((c) => c.status == 'Resolved').length, Colors.green),
      ]),
      const SizedBox(height: 24),
      const Text('All Complaints', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      if (all.isEmpty) const _EmptyState(text: 'No complaints have been submitted.'),
      ...all.map((c) => ComplaintCard(complaint: c, isAdmin: true, onStatusChanged: () => setState(() {}))),
    ]));
  }
  Widget _adminStat(String label, int value, Color color) => Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
    child: Column(children: [Text('$value', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: color)),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.black54))])));
}

class ComplaintCard extends StatelessWidget {
  final CampusComplaint complaint;
  final bool isAdmin;
  final VoidCallback? onStatusChanged;
  const ComplaintCard({super.key, required this.complaint, this.isAdmin = false, this.onStatusChanged});
  Color get statusColor => complaint.status == 'Resolved' ? Colors.green :
    complaint.status == 'In Progress' ? Colors.deepPurple : Colors.orange;
  @override
  Widget build(BuildContext context) => Card(color: Colors.white, elevation: 0,
    margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(complaint.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
        Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(color: statusColor.withOpacity(.12), borderRadius: BorderRadius.circular(20)),
          child: Text(complaint.status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold))),
      ]),
      const SizedBox(height: 7),
      Text('${complaint.category} • ${complaint.location}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
      if (isAdmin) Text('By ${complaint.studentName} (${complaint.roll})',
        style: const TextStyle(color: Colors.black54, fontSize: 12)),
      const SizedBox(height: 8),
      Text(complaint.description),
      const SizedBox(height: 8),
      Text('Complaint ID: #${complaint.id}', style: const TextStyle(color: Colors.black45, fontSize: 11)),
      if (isAdmin) Align(alignment: Alignment.centerRight, child: DropdownButton<String>(
        value: complaint.status, underline: const SizedBox(),
        items: ['Pending', 'In Progress', 'Resolved'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
        onChanged: (v) { if (v != null) { complaint.status = v; onStatusChanged?.call(); } },
      )),
    ])));
}

class _EmptyState extends StatelessWidget {
  final String text;
  const _EmptyState({required this.text});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
    child: Column(children: [const Icon(Icons.inbox_outlined, size: 38, color: Colors.black38),
      const SizedBox(height: 8), Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54))]));
}
